import SwiftUI
internal import AVFoundation
import UIKit

struct LoopingVideoView: UIViewRepresentable {

    let videoURL: URL
    let thumbnailURL: URL?

    var gravity: AVLayerVideoGravity = .resizeAspectFill
    var isMuted: Bool = true
    var autoplay: Bool = true
    var playbackRate: Float = 1.0
    var restartToken: Int = 0

    // MARK: - Playback callbacks

    var onTimeChanged: ((Double, Double) -> Void)? = nil

    func makeUIView(
        context: Context
    ) -> LoopingPlayerUIView {

        let view = LoopingPlayerUIView()

        view.onTimeChanged = onTimeChanged

        view.configure(
            videoURL: videoURL,
            thumbnailURL: thumbnailURL,
            gravity: gravity,
            isMuted: isMuted,
            autoplay: autoplay,
            playbackRate: playbackRate,
            restartToken: restartToken
        )

        return view
    }

    func updateUIView(
        _ uiView: LoopingPlayerUIView,
        context: Context
    ) {

        uiView.onTimeChanged = onTimeChanged

        uiView.configure(
            videoURL: videoURL,
            thumbnailURL: thumbnailURL,
            gravity: gravity,
            isMuted: isMuted,
            autoplay: autoplay,
            playbackRate: playbackRate,
            restartToken: restartToken
        )
    }

    static func dismantleUIView(
        _ uiView: LoopingPlayerUIView,
        coordinator: ()
    ) {
        uiView.stop()
    }
}


// MARK: - Player

final class LoopingPlayerUIView: UIView {

    private let thumbnailImageView = UIImageView()
    private let playerLayer = AVPlayerLayer()

    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?

    private var currentURL: URL?
    private var currentRestartToken = 0

    private var currentMuted = true
    private var currentAutoplay = true
    private var currentPlaybackRate: Float = 1.0

    private var timeObserver: Any?

    var onTimeChanged: ((Double, Double) -> Void)?

    override init(
        frame: CGRect
    ) {
        super.init(frame: frame)

        isUserInteractionEnabled = false

        backgroundColor = .black
        clipsToBounds = true

        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.clipsToBounds = true

        addSubview(
            thumbnailImageView
        )

        playerLayer.videoGravity = .resizeAspectFill

        layer.addSublayer(
            playerLayer
        )
    }

    required init?(
        coder: NSCoder
    ) {
        fatalError()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        thumbnailImageView.frame = bounds

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        playerLayer.frame = bounds

        CATransaction.commit()
    }

    func configure(
        videoURL: URL,
        thumbnailURL: URL?,
        gravity: AVLayerVideoGravity,
        isMuted: Bool,
        autoplay: Bool,
        playbackRate: Float,
        restartToken: Int
    ) {

        currentMuted = isMuted
        currentAutoplay = autoplay
        currentPlaybackRate = playbackRate

        playerLayer.videoGravity = gravity

        if currentURL != videoURL {

            currentURL = videoURL

            load(
                url: videoURL
            )
        }

        player?.isMuted = isMuted

        if currentRestartToken != restartToken {

            currentRestartToken = restartToken

            restart()

            return
        }

        if autoplay {

            if player?.timeControlStatus != .playing {

                player?.playImmediately(
                    atRate: playbackRate
                )
            }

        } else {

            player?.pause()
        }
    }

    // MARK: - Load

    private func load(
        url: URL
    ) {

        destroyPlayer()

        let asset =
            VideoAssetCache.shared.asset(
                for: url
            )

        let item =
            AVPlayerItem(
                asset: asset
            )

        let queuePlayer =
            AVQueuePlayer()

        queuePlayer.isMuted =
            currentMuted

        queuePlayer
            .automaticallyWaitsToMinimizeStalling =
            true

        let newLooper =
            AVPlayerLooper(
                player: queuePlayer,
                templateItem: item
            )

        player =
            queuePlayer

        looper =
            newLooper

        playerLayer.player =
            queuePlayer

        addTimeObserver()

        if currentAutoplay {

            queuePlayer
                .playImmediately(
                    atRate:
                        currentPlaybackRate
                )
        }
    }

    // MARK: - Time Observer

    private func addTimeObserver() {

        guard
            let player
        else {
            return
        }

        removeTimeObserver()

        let interval =
            CMTime(
                seconds: 0.25,
                preferredTimescale: 600
            )

        timeObserver =
            player
                .addPeriodicTimeObserver(
                    forInterval: interval,
                    queue: .main
                ) { [weak self] time in

                    guard
                        let self,
                        let item =
                            player.currentItem
                    else {
                        return
                    }

                    let current =
                        time.seconds

                    let duration =
                        item.duration.seconds

                    guard
                        current.isFinite,
                        duration.isFinite,
                        duration > 0
                    else {
                        return
                    }

                    self.onTimeChanged?(
                        current,
                        duration
                    )
                }
    }

    // MARK: - Restart

    private func restart() {

        guard
            let player
        else {
            return
        }

        player.pause()

        player.seek(
            to: .zero,
            toleranceBefore: .zero,
            toleranceAfter: .zero
        ) { [weak self] finished in

            guard
                finished,
                let self
            else {
                return
            }

            if self.currentAutoplay {

                player
                    .playImmediately(
                        atRate:
                            self.currentPlaybackRate
                    )
            }
        }
    }

    // MARK: - Stop

    func stop() {

        removeTimeObserver()

        destroyPlayer()

        currentURL = nil
    }

    private func removeTimeObserver() {

        guard
            let timeObserver,
            let player
        else {
            return
        }

        player.removeTimeObserver(
            timeObserver
        )

        self.timeObserver =
            nil
    }

    private func destroyPlayer() {

        removeTimeObserver()

        player?.pause()

        playerLayer.player =
            nil

        looper =
            nil

        player?
            .removeAllItems()

        player =
            nil
    }
}
