import FirebaseFirestore
import Foundation

/// The single document every device in a room shares (`rooms/{roomID}`) —
/// deck/settings/reveal state, owned by whoever currently believes it's
/// host. Any current participant is allowed to write this document (see
/// the Firestore security rules in the repo README) so someone else can
/// take over when the creator leaves (see `FirebaseSessionTransport.hostID`).
struct FirebaseRoomDocument: Codable {
    var hostID: String
    /// Never changes. Missing in rooms made by app versions before 1.0.1 (iOS) / 1.0.5 (Android).
    var creatorID: String?
    var hostHeartbeatAt: Date
    var deckRaw: String
    var twoRoundsEnabled: Bool
    var isRevealed: Bool
    var epoch: Int

    static let collection = "rooms"

    init(hostID: String, deckRaw: String, twoRoundsEnabled: Bool) {
        self.hostID = hostID
        self.creatorID = hostID
        self.hostHeartbeatAt = Date()
        self.deckRaw = deckRaw
        self.twoRoundsEnabled = twoRoundsEnabled
        self.isRevealed = false
        self.epoch = 0
    }
}
