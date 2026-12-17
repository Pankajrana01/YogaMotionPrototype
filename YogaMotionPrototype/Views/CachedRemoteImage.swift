import SwiftUI
import UIKit
import Combine

private final class RemoteImageMemoryCache {
    static let shared = RemoteImageMemoryCache()

    let cache = NSCache<NSURL, UIImage>()

    private init() {
        cache.countLimit = 80
        cache.totalCostLimit = 50 * 1024 * 1024
    }
}

@MainActor
private final class CachedRemoteImageLoader: ObservableObject {
    @Published var image: UIImage?

    private var task: Task<Void, Never>?
    private var loadedURL: URL?

    func load(_ url: URL?) {
        guard loadedURL != url else { return }

        task?.cancel()
        loadedURL = url
        image = nil

        guard let url else { return }

        if let cached = RemoteImageMemoryCache.shared.cache.object(
            forKey: url as NSURL
        ) {
            image = cached
            return
        }

        task = Task {
            do {
                var request = URLRequest(url: url)
                request.cachePolicy = .returnCacheDataElseLoad
                request.timeoutInterval = 20

                let (data, response) = try await URLSession.shared.data(
                    for: request
                )

                guard !Task.isCancelled,
                      let http = response as? HTTPURLResponse,
                      200..<300 ~= http.statusCode,
                      let uiImage = UIImage(data: data) else {
                    return
                }

                URLCache.shared.storeCachedResponse(
                    CachedURLResponse(
                        response: response,
                        data: data
                    ),
                    for: request
                )

                RemoteImageMemoryCache.shared.cache.setObject(
                    uiImage,
                    forKey: url as NSURL,
                    cost: data.count
                )

                image = uiImage
            } catch {
                // Thumbnail failure should never block detail interaction.
            }
        }
    }

    deinit {
        task?.cancel()
    }
}

struct CachedRemoteImage: View {
    let url: URL?

    @StateObject private var loader = CachedRemoteImageLoader()

    var body: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.white.opacity(0.08)
            }
        }
        .task(id: url) {
            loader.load(url)
        }
    }
}
