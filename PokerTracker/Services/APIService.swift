import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case missingAPIURL
    case badServerResponse(Int)
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:           return "The API URL is invalid."
        case .missingAPIURL:        return "No API URL configured. Please check Settings."
        case .badServerResponse(let code): return "Server returned status code \(code)."
        case .encodingFailed:       return "Failed to encode the session data."
        }
    }
}

final class APIService {

    // MARK: - Singleton

    static let shared = APIService()
    private init() {}

    // MARK: - Upload

    func uploadSession(_ session: GameSession, apiURL: String, apiToken: String) async throws {
        guard !apiURL.isEmpty else { throw APIError.missingAPIURL }
        guard let url = URL(string: apiURL) else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        addAuth(token: apiToken, to: &request)

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        guard let body = try? encoder.encode(session) else { throw APIError.encodingFailed }
        request.httpBody = body

        let (_, response) = try await URLSession.shared.data(for: request)
        try validate(response)
    }

    // MARK: - Fetch Players

    func fetchPlayers(apiURL: String, apiToken: String) async throws -> [AvailablePlayer] {
        guard !apiURL.isEmpty else { throw APIError.missingAPIURL }
        guard let url = URL(string: apiURL + "/players.php") else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        addAuth(token: apiToken, to: &request)

        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)

        return try JSONDecoder().decode([AvailablePlayer].self, from: data)
    }

    // MARK: - Helpers

    private func addAuth(token: String, to request: inout URLRequest) {
        guard !token.isEmpty else { return }
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }

    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { throw APIError.badServerResponse(0) }
        guard http.statusCode == 200 else { throw APIError.badServerResponse(http.statusCode) }
    }
}
