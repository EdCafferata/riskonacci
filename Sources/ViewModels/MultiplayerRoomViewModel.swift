import Foundation
import Observation

/// Likelihood and Impact are tracked separately — a participant's Impact
/// pick must not overwrite their Likelihood pick, since the combined
/// reveal needs both at once.
struct VoteState {
    var likelihoodLabel: String?
    var impactLabel: String?
    var singleLabel: String?

    var hasVoted: Bool {
        singleLabel != nil || likelihoodLabel != nil || impactLabel != nil
    }
}

/// Room state for a live multiplayer session, backed by Firebase
/// (`FirebaseSessionTransport`) — every device reads/writes the same
/// Firestore room, so "host" isn't a role assigned at connect time, it's
/// whoever currently has the lexicographically smallest participant ID
/// among everyone still present, recomputed independently by each device
/// from its own view of the participant list. If the host disappears,
/// everyone else already agrees on who's next without any handoff
/// message.
@MainActor
@Observable
final class MultiplayerRoomViewModel {
    private(set) var roomID: String = ""
    private(set) var participants: [SessionParticipant] = []
    private(set) var selectedDeck: Deck = .risk
    var twoRoundsEnabled = true
    private(set) var votes: [String: VoteState] = [:]
    private(set) var isRevealed = false
    private(set) var connectionState: ConnectionState = .idle

    enum ConnectionState: Equatable {
        case idle, connecting, connected
    }

    private var transport: SessionTransport?
    private var localNickname = ""

    /// Nil until sign-in has completed. Stored (not read from the transport)
    /// so views update when it arrives.
    private(set) var localParticipantID: String?
    private(set) var connectError: LocalizedStringResource?
    private var connectTimeout: Task<Void, Never>?
    private static let connectTimeoutDuration: Duration = .seconds(15)

    /// Lexicographically smallest participant ID currently connected —
    /// the same rule evaluated independently on every device, so they
    /// always agree without needing to coordinate.
    var hostID: String? {
        participants.map(\.id).min()
    }

    var isHost: Bool {
        connectionState == .connected && hostID != nil && hostID == localParticipantID
    }

    var isTwoRoundFlow: Bool {
        selectedDeck == .risk && twoRoundsEnabled
    }

    func hostRoom(nickname: String) {
        roomID = RoomID.generate()
        connect(nickname: nickname) { $0.startHosting(roomID: roomID, nickname: nickname) }
    }

    func joinRoom(roomID: String, nickname: String) {
        self.roomID = roomID
        connect(nickname: nickname) { $0.join(roomID: roomID, nickname: nickname) }
    }

    private func connect(nickname: String, begin: (SessionTransport) -> Void) {
        leave()
        localNickname = nickname
        connectionState = .connecting

        let transport = FirebaseSessionTransport()
        wire(transport)
        self.transport = transport
        begin(transport)

        connectTimeout = Task { [weak self] in
            try? await Task.sleep(for: Self.connectTimeoutDuration)
            guard !Task.isCancelled, self?.connectionState == .connecting else { return }
            self?.handleConnectFailed(.noConnection)
        }
    }

    func leave() {
        connectTimeout?.cancel()
        connectTimeout = nil
        transport?.stop()
        transport = nil
        localParticipantID = nil
        participants = []
        votes = [:]
        isRevealed = false
        connectError = nil
        connectionState = .idle
    }

    // MARK: Host-only actions
    // "Host-only" is enforced by the `isHost` guard below, not by only the
    // host being able to reach the network — anyone could technically
    // send these, they just won't take effect locally unless the
    // election agrees they're host, and Firestore's security rules only
    // let a current participant write the shared room document at all.

    func selectDeck(_ deck: Deck) {
        guard isHost else { return }
        selectedDeck = deck
        resetRound()
        transport?.send(.deckChanged(deck))
    }

    func setTwoRoundsEnabled(_ enabled: Bool) {
        guard isHost else { return }
        twoRoundsEnabled = enabled
        resetRound()
        transport?.send(.settingsChanged(twoRoundsEnabled: enabled))
    }

    func resetRound() {
        guard isHost else { return }
        votes = [:]
        isRevealed = false
        transport?.send(.reset)
    }

    func reveal() {
        guard isHost else { return }
        isRevealed = true
        transport?.send(.reveal)
    }

    // MARK: Voting (any participant)

    /// The round the local player is on. Stays on Impact once both are done,
    /// so the cards shown and the vote being changed are always the same round.
    var localRound: RiskRound {
        guard let localID = localParticipantID, votes[localID]?.likelihoodLabel != nil else { return .likelihood }
        return .impact
    }

    /// The cards the local player can pick from right now.
    var localCards: [PokerCard] {
        guard isTwoRoundFlow else { return selectedDeck.cards }
        return localRound == .likelihood ? RiskAxis.likelihood.cards : RiskAxis.impact.cards
    }

    func pick(_ card: PokerCard) {
        // The second check drops a late tap on a card from the previous round.
        guard connectionState == .connected, let localID = localParticipantID,
              localCards.contains(where: { $0.label == card.label }) else { return }
        var state = votes[localID] ?? VoteState()
        let round: RiskRound? = isTwoRoundFlow ? localRound : nil

        switch round {
        case .likelihood: state.likelihoodLabel = card.label
        case .impact: state.impactLabel = card.label
        case nil: state.singleLabel = card.label
        }

        votes[localID] = state
        transport?.send(.vote(participantID: localID, round: round, cardLabel: card.label))
    }

    func hasVoted(_ participantID: String) -> Bool {
        votes[participantID]?.hasVoted ?? false
    }

    /// True once the local player has voted at least once in the current
    /// two-round flow, i.e. there's something to step back to.
    var canGoBack: Bool {
        guard isTwoRoundFlow, let localID = localParticipantID else { return false }
        return votes[localID]?.likelihoodLabel != nil
    }

    /// Steps back one round (Impact → Likelihood) so the answer can be
    /// changed, without discarding the other round's already-cast vote.
    func goBack() {
        guard let localID = localParticipantID, var state = votes[localID] else { return }
        let round: RiskRound
        if state.impactLabel != nil {
            state.impactLabel = nil
            round = .impact
        } else if state.likelihoodLabel != nil {
            state.likelihoodLabel = nil
            round = .likelihood
        } else {
            return
        }
        votes[localID] = state
        transport?.send(.clearRoundVote(participantID: localID, round: round))
    }

    // MARK: Wiring

    private func wire(_ transport: SessionTransport) {
        transport.onPeerConnected = { [weak self] id, nickname in
            self?.handlePeerConnected(id: id, nickname: nickname)
        }
        transport.onPeerDisconnected = { [weak self] id in
            self?.handlePeerDisconnected(id: id)
        }
        transport.onLocalParticipantReady = { [weak self] id in
            guard let self else { return }
            localParticipantID = id
            participants = [SessionParticipant(id: id, nickname: localNickname)]
        }
        transport.onConnected = { [weak self] in
            self?.connectTimeout?.cancel()
            self?.connectionState = .connected
        }
        transport.onConnectFailed = { [weak self] failure in
            self?.handleConnectFailed(failure)
        }
        transport.onVotesChanged = { [weak self] others in
            guard let self else { return }
            let own = localParticipantID.flatMap { self.votes[$0] }
            votes = others
            if let localParticipantID { votes[localParticipantID] = own }
        }
        transport.onReceive = { [weak self] message, senderID in
            self?.handle(message, from: senderID)
        }
    }

    private func handleConnectFailed(_ failure: ConnectFailure) {
        leave()
        connectError = switch failure {
        case .noConnection: "Check your internet connection and try again."
        case .roomNotFound: "Room not found. Check the code and try again."
        }
    }

    private func handlePeerConnected(id: String, nickname: String) {
        if !participants.contains(where: { $0.id == id }) {
            participants.append(SessionParticipant(id: id, nickname: nickname))
        }
    }

    private func handlePeerDisconnected(id: String) {
        participants.removeAll { $0.id == id }
        votes[id] = nil
    }

    private func handle(_ message: SessionMessage, from senderID: String) {
        switch message {
        case .hello, .roster, .vote, .clearVote, .clearRoundVote:
            break // arrive as documents, see onPeerConnected/onVotesChanged

        case .deckChanged(let deck):
            selectedDeck = deck

        case .settingsChanged(let twoRoundsEnabled):
            self.twoRoundsEnabled = twoRoundsEnabled

        case .reset:
            votes = [:]
            isRevealed = false

        case .reveal:
            isRevealed = true
        }
    }
}
