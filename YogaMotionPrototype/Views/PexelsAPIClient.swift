import Foundation

enum PexelsAPIError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case requestFailed(Int)
    case noPlayableVideos

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Pexels API key is missing."

        case .invalidResponse:
            return "Pexels returned an invalid response."

        case .requestFailed(let code):
            return "Pexels request failed with HTTP \(code)."

        case .noPlayableVideos:
            return "No playable MP4 videos were returned."
        }
    }
}

actor PexelsAPIClient {

    static let shared = PexelsAPIClient()

    // Paste your VALID Pexels API key here.
    private let apiKey = "JyZBXDzBSttrF4qsRPXc2FiQ4NflfueuNkpkn4sYQGlGhz8f4CFzYJzt"

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchYogaVideos(
        page: Int = 2,
        perPage: Int = 30
    ) async throws -> [PexelsVideo] {

        // MARK: - Validate API Key

        let key = apiKey.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !key.isEmpty,
              key != "PASTE_YOUR_VALID_PEXELS_API_KEY_HERE" else {
            throw PexelsAPIError.missingAPIKey
        }

        // MARK: - Build URL

        var components = URLComponents(
            string: "https://api.pexels.com/v1/videos/search"
        )

        components?.queryItems = [
            URLQueryItem(
                name: "query",
                value: "yoga meditation mindfulness wellness"
            ),
            URLQueryItem(
                name: "orientation",
                value: "portrait"
            ),
            URLQueryItem(
                name: "size",
                value: "medium"
            ),
            URLQueryItem(
                name: "page",
                value: "\(page)"
            ),
            URLQueryItem(
                name: "per_page",
                value: "\(min(perPage, 80))"
            )
        ]

        guard let url = components?.url else {
            throw PexelsAPIError.invalidResponse
        }

        print("🌐 Pexels URL:", url.absoluteString)

        // MARK: - Request

        var request = URLRequest(url: url)

        request.httpMethod = "GET"

        request.setValue(
            key,
            forHTTPHeaderField: "Authorization"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 30

        // MARK: - Perform Request

        let (data, response) = try await session.data(
            for: request
        )

        // MARK: - Validate Response

        guard let httpResponse = response as? HTTPURLResponse else {
            throw PexelsAPIError.invalidResponse
        }

        print(
            "📡 Pexels HTTP Status:",
            httpResponse.statusCode
        )

        guard 200..<300 ~= httpResponse.statusCode else {

            if let responseText = String(
                data: data,
                encoding: .utf8
            ) {
                print(
                    "❌ Pexels Response:",
                    responseText
                )
            }

            throw PexelsAPIError.requestFailed(
                httpResponse.statusCode
            )
        }

        // MARK: - Decode

        let decoder = JSONDecoder()

        let decoded = try decoder.decode(
            PexelsVideoResponse.self,
            from: data
        )

        print(
            "🎬 Videos received:",
            decoded.videos.count
        )

        // MARK: - Filter Playable Videos

        let playableVideos = decoded.videos.filter {
            $0.preferredVideoURL != nil
        }

        print(
            "▶️ Playable videos:",
            playableVideos.count
        )

        guard !playableVideos.isEmpty else {
            throw PexelsAPIError.noPlayableVideos
        }

        return playableVideos
    }
}
