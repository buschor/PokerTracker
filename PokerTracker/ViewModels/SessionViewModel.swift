import Foundation
import Combine

final class SessionViewModel: ObservableObject {

    // MARK: - Session State

    @Published var players: [Player] = []
    @Published var location: String = ""
    @Published var date: Date = Date()
    @Published var sessionHands: Int = 0

    // MARK: - UI State

    @Published var availablePlayers: [AvailablePlayer] = []
    @Published var isLoadingPlayers: Bool = false
    @Published var isUploading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Computed

    var totalSaldo: Double {
        players.reduce(0) { $0 + $1.saldo }
    }

    // MARK: - Session Actions

    func clearAll() {
        players.removeAll()
        location = ""
        sessionHands = 0
        date = Date()
    }

    func addPlayer(_ available: AvailablePlayer) {
        guard !players.contains(where: { $0.apiId == available.id }) else { return }
        players.append(Player(apiId: available.id, name: available.name, status: available.status))
    }

    func removePlayer(at index: Int) {
        guard players.indices.contains(index) else { return }
        players.remove(at: index)
    }

    // MARK: - Network

    func uploadSession(apiURL: String, apiToken: String) {
        let session = GameSession(
            location: location,
            date: date,
            sessionHands: sessionHands,
            players: players
        )

        isUploading = true
        errorMessage = nil

        Task {
            do {
                try await APIService.shared.uploadSession(session, apiURL: apiURL, apiToken: apiToken)
                DispatchQueue.main.async {
                    self.clearAll()
                    self.isUploading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isUploading = false
                }
            }
        }
    }

    func loadPlayers(apiURL: String, apiToken: String) {
        guard !apiURL.isEmpty else { return }

        isLoadingPlayers = true
        errorMessage = nil

        Task {
            do {
                let fetched = try await APIService.shared.fetchPlayers(apiURL: apiURL, apiToken: apiToken)
                DispatchQueue.main.async {
                    self.availablePlayers = fetched
                    self.isLoadingPlayers = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isLoadingPlayers = false
                }
            }
        }
    }
}
