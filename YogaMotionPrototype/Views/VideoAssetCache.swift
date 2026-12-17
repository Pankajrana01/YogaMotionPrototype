import Foundation
internal import AVFoundation

/// Small in-memory cache for remote video assets.
///
/// Important:
/// - We cache AVURLAsset, not AVPlayerItem.
/// - AVPlayerItem should not be shared by several AVPlayers.
/// - Prefetch only loads metadata for nearby videos, so detail switching is smoother
///   without creating a row of active video players.
final class VideoAssetCache {
    
    static let shared =
        VideoAssetCache()

    private let lock =
        NSLock()

    private var assets:
        [URL: AVURLAsset] = [:]

    private init() {}

    func asset(
        for url: URL
    ) -> AVURLAsset {

        lock.lock()

        defer {
            lock.unlock()
        }

        if let cached =
            assets[url] {

            return cached
        }

        let asset =
            AVURLAsset(
                url: url,
                options: [
                    AVURLAssetPreferPreciseDurationAndTimingKey:
                        false
                ]
            )

        assets[url] =
            asset

        return asset
    }

    func prefetch(
        _ urls: [URL]
    ) {

        let uniqueURLs =
            Array(
                Set(urls)
            )
            .prefix(8)

        for url in uniqueURLs {

            let asset =
                asset(
                    for: url
                )

            Task.detached(
                priority: .utility
            ) {

                _ = try? await asset.load(
                    .isPlayable
                )

                _ = try? await asset.load(
                    .duration
                )
            }
        }
    }
}
