import Foundation

struct GameSession: Codable {
    var location: String
    var date: Date
    var sessionHands: Int
    var players: [Player]
}
