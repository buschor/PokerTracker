import Foundation

struct Player: Identifiable, Codable {
    var id = UUID()
    var apiId: Int
    var name: String
    var status: Int

    var wonHands: Int = 0
    var buyIns: Int = 0
    var saldo: Double = 0.0
    var playedHands: Int = 0
}
