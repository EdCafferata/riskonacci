import FirebaseAuth
import FirebaseFirestore
import Foundation

/// Multiplayer transport backed by Firebase — replaces both the old
/// local-network mesh (MultipeerConnectivity) and CloudKit-signaled
/// online rooms with one shared backend that works identically for
/// local and remote play, and interoperates with the Android app (which
/// speaks the exact same Firestore schema). "Nearby" vs "Online" is now
/// purely a UI label, not a different transport.
///
/// Real-time Firestore listeners replace CloudKit's polling loop — state
/// changes push to every device immediately instead of waiting for the
/// next poll tick. A lightweight heartbeat still runs periodically, but
/// only to broadcast "I'm still here" (`lastSeen`/`hostHeartbeatAt`), not
/// to fetch anything.
///
/// The room's creator is host for as long as they are present. While they
/// are away, it's the lexicographically smallest participant ID among the
/// active roster. Every device computes this independently (`hostID`), and
/// the Android app must use exactly the same rule. Firestore's security
/// rules (see the repo README) let *any* current participant write the
/// room document, so taking over needs no handoff.
@MainActor
final class FirebaseSessionTransport: SessionTransport {
    private static let heartbeatInterval: Duration = .seconds(5)
    private static let staleThreshold: TimeInterval = 15

    private(set) var localParticipantID: String = ""
    private var localNickname = ""
    private var roomID = ""

    private let db = Firestore.firestore()
    private var roomListener: ListenerRegistration?
    private var participantsListener: ListenerRegistration?
    private var votesListener: ListenerRegistration?
    private var heartbeatTask: Task<Void, Never>?

    private var hasReceivedInitialRoster = false
    private var activeParticipants: [String: Date] = [:]
    private var creatorID: String?
    private var publishedHostID: String?
    private var knownDeckRaw: String?
    private var knownTwoRoundsEnabled: Bool?
    private var knownEpoch: Int?
    private var knownIsRevealed: Bool?
    private var latestVotes: [FirebaseVoteDocument] = []
    private var hasSignaledConnected = false
    private var isStopped = false

    var onReceive: ((SessionMessage, String) -> Void)?
    var onPeerConnected: ((String, String) -> Void)?
    var onPeerDisconnected: ((String) -> Void)?
    var onLocalParticipantReady: ((String) -> Void)?
    var onConnected: (() -> Void)?
    var onConnectFailed: ((ConnectFailure) -> Void)?
    var onVotesChanged: (([String: VoteState]) -> Void)?
    var onHostChanged: ((String) -> Void)?

    /// Nil until both the roster and the room have arrived, so a just-joined
    /// device doesn't briefly conclude it's host because it sees only itself
    /// or doesn't know the creator yet.
    private var hostID: String? {
        guard hasReceivedInitialRoster, knownEpoch != nil else { return nil }
        if let creatorID, activeParticipants[creatorID] != nil { return creatorID }
        return activeParticipants.keys.min()
    }

    private var computedLocalIsHost: Bool { hostID == localParticipantID }

    private var roomRef: DocumentReference { db.collection(FirebaseRoomDocument.collection).document(roomID) }

    func startHosting(roomID: String, nickname: String) {
        self.roomID = roomID
        localNickname = nickname
        Task {
            guard await ensureSignedIn() else { return }
            let room = FirebaseRoomDocument(hostID: localParticipantID, deckRaw: Deck.risk.rawValue, twoRoundsEnabled: true)
            do {
                try await write(room, to: roomRef)
            } catch {
                fail(.noConnection)
                return
            }
            await enterRoom()
        }
    }

    func join(roomID: String, nickname: String) {
        self.roomID = roomID
        localNickname = nickname
        Task {
            guard await ensureSignedIn() else { return }
            do {
                // `.server`: a cached copy says nothing about whether the room exists.
                guard try await roomRef.getDocument(source: .server).exists else {
                    fail(.roomNotFound)
                    return
                }
            } catch {
                fail(.noConnection)
                return
            }
            await enterRoom()
        }
    }

    /// The participant document has to be on the server before listening:
    /// the security rules only let a participant write the room.
    private func enterRoom() async {
        guard !isStopped else { return }
        activeParticipants[localParticipantID] = Date()
        do {
            try await write(FirebaseParticipantDocument(nickname: localNickname), to: ownParticipantRef)
        } catch {
            fail(.noConnection)
            return
        }
        guard !isStopped else { return }
        startListening()
        startHeartbeat()
    }

    private func fail(_ failure: ConnectFailure) {
        guard !isStopped else { return }
        onConnectFailed?(failure)
    }

    private var ownParticipantRef: DocumentReference {
        roomRef.collection(FirebaseParticipantDocument.collection).document(localParticipantID)
    }

    /// Returns once the server has accepted the write.
    private func write<Document: Encodable>(_ document: Document, to ref: DocumentReference) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            do {
                try ref.setData(from: document) { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    func stop() {
        isStopped = true
        roomListener?.remove()
        participantsListener?.remove()
        votesListener?.remove()
        heartbeatTask?.cancel()
        roomListener = nil
        participantsListener = nil
        votesListener = nil
        heartbeatTask = nil

        activeParticipants = [:]
        hasReceivedInitialRoster = false
        // Not signed in yet: nothing was written, and an empty document ID crashes Firestore.
        guard !localParticipantID.isEmpty else { return }

        let capturedRoomRef = roomRef
        let participantID = localParticipantID
        Task {
            try? await capturedRoomRef.collection(FirebaseParticipantDocument.collection).document(participantID).delete()
            for key in FirebaseVoteDocument.RoundKey.allCases {
                try? await capturedRoomRef.collection(FirebaseVoteDocument.collection)
                    .document(FirebaseVoteDocument.documentID(participantID: participantID, roundKey: key))
                    .delete()
            }
        }
    }

    // MARK: Auth

    /// Returns false (and reports the failure) when there is no usable ID —
    /// callers must stop there, an empty document ID crashes Firestore.
    private func ensureSignedIn() async -> Bool {
        if let user = Auth.auth().currentUser {
            localParticipantID = user.uid
        } else if let result = try? await Auth.auth().signInAnonymously() {
            localParticipantID = result.user.uid
        } else {
            fail(.noConnection)
            return false
        }
        guard !isStopped else { return false }
        onLocalParticipantReady?(localParticipantID)
        return true
    }

    // MARK: Sending

    func send(_ message: SessionMessage) {
        guard !localParticipantID.isEmpty else { return }
        switch message {
        case .hello, .roster:
            break // identity/roster travel via Participant documents, not messages

        case .deckChanged(let deck):
            updateRoom(["deckRaw": deck.rawValue])

        case .settingsChanged(let twoRoundsEnabled):
            updateRoom(["twoRoundsEnabled": twoRoundsEnabled])

        case .reset:
            updateRoom(["epoch": FieldValue.increment(Int64(1)), "isRevealed": false])

        case .reveal:
            updateRoom(["isRevealed": true])

        case .vote(let participantID, let round, let cardLabel):
            guard participantID == localParticipantID, let epoch = knownEpoch else { return }
            let roundKey = FirebaseVoteDocument.RoundKey(round)
            let doc = FirebaseVoteDocument(participantID: participantID, roundKey: roundKey, cardLabel: cardLabel, epoch: epoch)
            try? voteRef(participantID: participantID, roundKey: roundKey).setData(from: doc)

        case .clearVote(let participantID):
            guard participantID == localParticipantID else { return }
            for key in FirebaseVoteDocument.RoundKey.allCases {
                voteRef(participantID: participantID, roundKey: key).delete()
            }

        case .clearRoundVote(let participantID, let round):
            guard participantID == localParticipantID else { return }
            voteRef(participantID: participantID, roundKey: .init(round)).delete()
        }
    }

    /// Writes only the given fields. Rewriting the whole document would let
    /// a heartbeat or a second change undo a reveal or reset made meanwhile.
    /// Only the host writes; a failed write is dropped rather than fatal.
    private func updateRoom(_ fields: [String: Any]) {
        guard computedLocalIsHost else { return }
        var fields = fields
        fields["hostID"] = localParticipantID
        fields["hostHeartbeatAt"] = Date()
        roomRef.updateData(fields)
    }

    private func voteRef(participantID: String, roundKey: FirebaseVoteDocument.RoundKey) -> DocumentReference {
        roomRef.collection(FirebaseVoteDocument.collection)
            .document(FirebaseVoteDocument.documentID(participantID: participantID, roundKey: roundKey))
    }

    // MARK: Real-time listeners

    private func startListening() {
        roomListener = roomRef.addSnapshotListener { [weak self] snapshot, _ in
            guard let self, let snapshot, let room = try? snapshot.data(as: FirebaseRoomDocument.self) else { return }
            Task { @MainActor in self.handleRoomUpdate(room) }
        }

        participantsListener = roomRef.collection(FirebaseParticipantDocument.collection)
            .addSnapshotListener(includeMetadataChanges: true) { [weak self] snapshot, _ in
                guard let self, let snapshot else { return }
                let isFromServer = !snapshot.metadata.isFromCache
                var seen: [String: (Date, String)] = [:]
                for doc in snapshot.documents {
                    guard let participant = try? doc.data(as: FirebaseParticipantDocument.self) else { continue }
                    seen[doc.documentID] = (participant.lastSeen, participant.nickname)
                }
                Task { @MainActor in self.handleParticipantsUpdate(seen, isFromServer: isFromServer) }
            }

        votesListener = roomRef.collection(FirebaseVoteDocument.collection)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self, let snapshot else { return }
                let votes = snapshot.documents.compactMap { try? $0.data(as: FirebaseVoteDocument.self) }
                Task { @MainActor in self.handleVotesUpdate(votes) }
            }
    }

    private func handleRoomUpdate(_ room: FirebaseRoomDocument) {
        guard !isStopped else { return }
        // Older app versions rewrite the room without this field: keep what we know.
        creatorID = room.creatorID ?? creatorID
        if knownDeckRaw != room.deckRaw {
            knownDeckRaw = room.deckRaw
            if let deck = Deck(rawValue: room.deckRaw) {
                onReceive?(.deckChanged(deck), room.hostID)
            }
        }
        if knownTwoRoundsEnabled != room.twoRoundsEnabled {
            knownTwoRoundsEnabled = room.twoRoundsEnabled
            onReceive?(.settingsChanged(twoRoundsEnabled: room.twoRoundsEnabled), room.hostID)
        }
        let isNewRound = knownEpoch != nil && knownEpoch != room.epoch
        if isNewRound {
            onReceive?(.reset, room.hostID)
        }
        knownEpoch = room.epoch
        publishVotes()
        if isNewRound || knownIsRevealed != room.isRevealed {
            knownIsRevealed = room.isRevealed
            if room.isRevealed {
                onReceive?(.reveal, room.hostID)
            }
        }
        publishHost()
        signalConnectedIfReady()
    }

    private func handleParticipantsUpdate(_ seen: [String: (Date, String)], isFromServer: Bool) {
        guard !isStopped else { return }
        // The cache may hold only our own document; electing a host from
        // that would make every newcomer host for a moment.
        guard hasReceivedInitialRoster || isFromServer else { return }
        hasReceivedInitialRoster = true
        let now = Date()
        let fresh = seen.filter { now.timeIntervalSince($0.value.0) < Self.staleThreshold }

        for (id, value) in fresh where activeParticipants[id] == nil {
            activeParticipants[id] = value.0
            if id != localParticipantID {
                onPeerConnected?(id, value.1)
            }
        }
        for id in activeParticipants.keys where fresh[id] == nil {
            activeParticipants[id] = nil
            if id != localParticipantID {
                onPeerDisconnected?(id)
            }
        }
        for (id, value) in fresh {
            activeParticipants[id] = value.0
        }
        publishVotes()
        publishHost()
        signalConnectedIfReady()
    }

    private func publishHost() {
        guard let hostID, hostID != publishedHostID else { return }
        publishedHostID = hostID
        onHostChanged?(hostID)
    }

    /// Needs both: without the roster there is no host, without the room's
    /// epoch a vote can't be sent.
    private func signalConnectedIfReady() {
        guard !hasSignaledConnected, hasReceivedInitialRoster, knownEpoch != nil else { return }
        hasSignaledConnected = true
        onConnected?()
    }

    private func handleVotesUpdate(_ votes: [FirebaseVoteDocument]) {
        latestVotes = votes
        publishVotes()
    }

    /// Votes, room and roster arrive in any order, so this runs after each
    /// of them and always reports the full picture.
    private func publishVotes() {
        guard !isStopped, let epoch = knownEpoch else { return }
        var states: [String: VoteState] = [:]
        for vote in latestVotes where vote.epoch == epoch
            && vote.participantID != localParticipantID
            && activeParticipants[vote.participantID] != nil {
            switch vote.roundKey {
            case .single: states[vote.participantID, default: VoteState()].singleLabel = vote.cardLabel
            case .likelihood: states[vote.participantID, default: VoteState()].likelihoodLabel = vote.cardLabel
            case .impact: states[vote.participantID, default: VoteState()].impactLabel = vote.cardLabel
            }
        }
        onVotesChanged?(states)
    }

    // MARK: Heartbeat

    private func startHeartbeat() {
        heartbeatTask?.cancel()
        heartbeatTask = Task { [weak self] in
            while !Task.isCancelled {
                self?.sendHeartbeat()
                try? await Task.sleep(for: Self.heartbeatInterval)
            }
        }
    }

    private func sendHeartbeat() {
        try? ownParticipantRef.setData(from: FirebaseParticipantDocument(nickname: localNickname))
        if computedLocalIsHost {
            updateRoom([:]) // always stamps hostID/hostHeartbeatAt
        }
    }
}
