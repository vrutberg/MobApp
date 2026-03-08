import Foundation

typealias ParticipantId = UUID

struct Participant: Hashable, Equatable, Identifiable {
    var id: ParticipantId
    var name: String
}
