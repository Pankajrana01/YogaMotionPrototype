import SwiftUI
internal import AVFoundation

struct FloatingMasonryView: View {

    let practices: [YogaPractice]
    let namespace: Namespace.ID
    let onTap: (YogaPractice) -> Void

    // MARK: - Motion Path

    private struct MotionPath {

        let start: CGPoint
        let end: CGPoint

        let startScale: CGFloat
        let endScale: CGFloat

        let baseWidth: CGFloat
        let aspect: CGFloat

        let duration: TimeInterval
        let phase: Double

        let rotation: Double
        let cornerRadius: CGFloat
    }

    // MARK: - Layout
    //
    // Updated:
    // - Cards start much larger
    // - More balanced distribution
    // - Reference-like vertical + horizontal cards
    // - Still grows toward viewer
    // - Still travels outside screen
    //
    // Around 8 active AVPlayers is a good balance for remote Pexels videos.

    private let paths: [MotionPath] = [

        // MARK: - Large upper-left

        .init(
            start: .init(x: 0.42, y: 0.34),
            end: .init(x: -0.32, y: -0.18),

            startScale: 0.82,
            endScale: 1.85,

            baseWidth: 170,
            aspect: 0.76,

            duration: 6.2,
            phase: 0.00,

            rotation: -2.0,
            cornerRadius: 22
        ),

        // MARK: - Upper-right landscape

        .init(
            start: .init(x: 0.58, y: 0.32),
            end: .init(x: 1.28, y: -0.12),

            startScale: 0.76,
            endScale: 1.82,

            baseWidth: 185,
            aspect: 1.42,

            duration: 6.6,
            phase: 0.14,

            rotation: 1.5,
            cornerRadius: 22
        ),

        // MARK: - Right portrait

        .init(
            start: .init(x: 0.59, y: 0.43),
            end: .init(x: 1.27, y: 0.40),

            startScale: 0.72,
            endScale: 1.88,

            baseWidth: 165,
            aspect: 0.76,

            duration: 6.0,
            phase: 0.27,

            rotation: 1.0,
            cornerRadius: 21
        ),

        // MARK: - Left portrait

        .init(
            start: .init(x: 0.41, y: 0.46),
            end: .init(x: -0.28, y: 0.59),

            startScale: 0.74,
            endScale: 1.90,

            baseWidth: 160,
            aspect: 0.72,

            duration: 6.8,
            phase: 0.39,

            rotation: -1.4,
            cornerRadius: 21
        ),

        // MARK: - Center portrait

        .init(
            start: .init(x: 0.48, y: 0.48),
            end: .init(x: 0.11, y: 1.26),

            startScale: 0.68,
            endScale: 1.88,

            baseWidth: 145,
            aspect: 0.74,

            duration: 6.3,
            phase: 0.52,

            rotation: -0.8,
            cornerRadius: 19
        ),

        // MARK: - Center/right landscape

        .init(
            start: .init(x: 0.55, y: 0.50),
            end: .init(x: 0.96, y: 1.28),

            startScale: 0.77,
            endScale: 1.92,

            baseWidth: 178,
            aspect: 1.38,

            duration: 6.5,
            phase: 0.65,

            rotation: 1.4,
            cornerRadius: 22
        ),

        // MARK: - Upper-center

        .init(
            start: .init(x: 0.50, y: 0.39),
            end: .init(x: 0.40, y: -0.28),

            startScale: 0.66,
            endScale: 1.78,

            baseWidth: 150,
            aspect: 0.78,

            duration: 6.9,
            phase: 0.78,

            rotation: 0.6,
            cornerRadius: 19
        ),

        // MARK: - Bottom-center

        .init(
            start: .init(x: 0.51, y: 0.54),
            end: .init(x: 0.54, y: 1.30),

            startScale: 0.72,
            endScale: 1.92,

            baseWidth: 175,
            aspect: 1.32,

            duration: 6.4,
            phase: 0.90,

            rotation: -0.5,
            cornerRadius: 22
        )
    ]
    // MARK: - Body

    var body: some View {

        GeometryReader { proxy in

            if practices.isEmpty {

                Color.clear

            } else {

                TimelineView(
                    .animation(
                        minimumInterval: 1.0 / 60.0
                    )
                ) { context in

                    ZStack {

                        ForEach(
                            Array(paths.enumerated()),
                            id: \.offset
                        ) { index, path in

                            let practice =
                                practices[
                                    index %
                                    practices.count
                                ]

                            let progress =
                                progress(
                                    for: path,
                                    at: context.date
                                )

                            let eased =
                                depthEase(progress)

                            let x =
                                interpolate(
                                    path.start.x,
                                    path.end.x,
                                    eased
                                )

                            let y =
                                interpolate(
                                    path.start.y,
                                    path.end.y,
                                    eased
                                )

                            let scale =
                                interpolate(
                                    path.startScale,
                                    path.endScale,
                                    eased
                                )

                            let opacity =
                                visibility(
                                    for: progress
                                )

                            let width =
                                path.baseWidth *
                                scale

                            let height =
                                width /
                                path.aspect

                            // MARK: Video Card

                            practiceCard(
                                practice: practice,
                                path: path,
                                scale: scale,
                                width: width,
                                height: height
                            )
                            .position(
                                x:
                                    proxy.size.width *
                                    x,

                                y:
                                    proxy.size.height *
                                    y
                            )
                            .rotationEffect(
                                .degrees(
                                    path.rotation *
                                    eased
                                )
                            )
                            .opacity(opacity)

                            // Foreground cards naturally move above
                            // smaller/deeper cards.
                            .zIndex(
                                Double(
                                    eased * 100
                                )
                            )
                        }
                    }

                    // Important:
                    // animation remains inside device bounds
                    // while cards visually leave the screen.
                    .clipped()
                }
            }
        }
    }

    // MARK: - Practice Card

    @ViewBuilder
    private func practiceCard(
        practice: YogaPractice,
        path: MotionPath,
        scale: CGFloat,
        width: CGFloat,
        height: CGFloat
    ) -> some View {

        let cornerRadius = min(
            path.cornerRadius * (0.85 + scale * 0.15),
            30
        )

        ZStack {

            // MARK: - Video

            LoopingVideoView(
                videoURL: practice.videoURL,
                thumbnailURL: practice.thumbnailURL,
                gravity: .resizeAspectFill,
                isMuted: true,
                autoplay: true
            )
            .allowsHitTesting(false)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )

            // MARK: - Subtle Video Overlay

            LinearGradient(
                colors: [
                    .clear,
                    .black.opacity(0.02),
                    .black.opacity(0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }

        // IMPORTANT:
        // One single frame controls everything.
        .frame(
            width: width,
            height: height
        )

        // Anything outside the card is removed.
        .clipShape(
            RoundedRectangle(
                cornerRadius: cornerRadius,
                style: .continuous
            )
        )

        // Border uses EXACTLY the same shape/frame.
        .overlay {

            RoundedRectangle(
                cornerRadius: cornerRadius,
                style: .continuous
            )
            .strokeBorder(
                LinearGradient(
                    colors: [
                        .white.opacity(0.32),
                        .white.opacity(0.10),
                        .white.opacity(0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
            .allowsHitTesting(false)
        }

        .shadow(
            color: .black.opacity(0.30),
            radius: 18,
            x: 0,
            y: 10
        )

        // MARK: - Tap

        .contentShape(
            RoundedRectangle(
                cornerRadius: cornerRadius,
                style: .continuous
            )
        )
        .onTapGesture {
            onTap(practice)
        }

        .matchedGeometryEffect(
            id: "practice-\(practice.id)",
            in: namespace,
            isSource: true
        )
    }

    // MARK: - Animation Progress

    private func progress(
        for path: MotionPath,
        at date: Date
    ) -> CGFloat {

        let seconds =
            date
                .timeIntervalSinceReferenceDate

        let shifted =
            seconds +
            path.phase *
            path.duration

        let value =
            shifted
                .truncatingRemainder(
                    dividingBy:
                        path.duration
                )

        return CGFloat(
            value /
            path.duration
        )
    }

    // MARK: - Perspective Easing

    private func depthEase(
        _ t: CGFloat
    ) -> CGFloat {

        // Faster movement from the beginning
        // while still accelerating toward the edge.
        0.48 * t
        +
        0.52 * t * t * t
    }

    // MARK: - Visibility

    private func visibility(
        for t: CGFloat
    ) -> Double {

        if t < 0.02 {
            return Double(
                t / 0.02
            )
        }

        if t > 0.965 {
            return Double(
                max(
                    0,
                    (1 - t) / 0.035
                )
            )
        }

        return 1
    }

    // MARK: - Interpolation

    private func interpolate(
        _ from: CGFloat,
        _ to: CGFloat,
        _ progress: CGFloat
    ) -> CGFloat {

        from
        +
        (
            (to - from)
            *
            progress
        )
    }
}
