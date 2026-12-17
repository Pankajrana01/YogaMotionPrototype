//
//  YogaSessionView.swift
//  YogaMotionPrototype
//
//  Created by Pankaj Rana on 11/09/26.
//

import SwiftUI
internal import AVFoundation

struct YogaSessionView: View {

    let practice: YogaPractice
    let onClose: () -> Void

    @State private var isPlaying = true
    @State private var isMuted = false

    // MARK: Actual AVPlayer values

    @State private var currentTime: Double = 0
    @State private var duration: Double = 1
    @State private var showCompletion = false
    
    private var progress: Double {

        guard duration > 0 else {
            return 0
        }

        return min(
            max(
                currentTime / duration,
                0
            ),
            1
        )
    }

    var body: some View {

        ZStack {

            // MARK: Video

            LoopingVideoView(
                videoURL: practice.videoURL,
                thumbnailURL: practice.thumbnailURL,
                gravity: .resizeAspectFill,
                isMuted: isMuted,
                autoplay: isPlaying,
                onTimeChanged: { time, videoDuration in
                    currentTime = time
                    duration = videoDuration
                    
                    if videoDuration > 0, time >= videoDuration - 0.30, !showCompletion {
                        showCompletion = true
                    }
                }
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            // MARK: Gradient

            LinearGradient(
                stops: [
                    .init(
                        color: .black.opacity(0.30),
                        location: 0
                    ),
                    .init(
                        color: .clear,
                        location: 0.30
                    ),
                    .init(
                        color: .clear,
                        location: 0.55
                    ),
                    .init(
                        color: .black.opacity(0.35),
                        location: 0.72
                    ),
                    .init(
                        color: .black.opacity(0.90),
                        location: 1
                    )
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack {

                topBar

                Spacer()

                bottomContent
            }
            .padding(.horizontal, 20)
        }
        .fullScreenCover(
            isPresented:
                $showCompletion
        ) {

            YogaCompletionView(
                practice:
                    practice,

                watchedSeconds:
                    duration,

                onDone: {

                    showCompletion =
                        false

                    onClose()
                },

                onRepeat: {

                    currentTime = 0

                    showCompletion =
                        false

                    isPlaying =
                        true
                }
            )
        }
        .safeAreaPadding(.top, 8)
        .safeAreaPadding(.bottom, 14)
    }

    // MARK: - Top

    private var topBar: some View {

        HStack {

            Button {

                onClose()

            } label: {

                Image(
                    systemName:
                        "xmark"
                )
                .foregroundStyle(.white)
                .frame(
                    width: 44,
                    height: 44
                )
                .background(
                    .ultraThinMaterial,
                    in: Circle()
                )
            }

            Spacer()

            Text("Practice")
                .foregroundStyle(.white)

            Spacer()

            Button {

                isMuted.toggle()

            } label: {

                Image(
                    systemName:
                        isMuted
                        ? "speaker.slash.fill"
                        : "speaker.wave.2.fill"
                )
                .foregroundStyle(.white)
                .frame(
                    width: 44,
                    height: 44
                )
                .background(
                    .ultraThinMaterial,
                    in: Circle()
                )
            }
        }
    }

    // MARK: - Bottom

    private var bottomContent: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Text(
                practice.title
            )
            .font(
                .system(
                    size: 42,
                    weight: .heavy,
                    design: .rounded
                )
            )
            .foregroundStyle(.white)

            // MARK: Real video progress

            progressView

            controls
        }
    }

    // MARK: - Progress

    private var progressView: some View {

        VStack(spacing: 8) {

            GeometryReader { proxy in

                ZStack(
                    alignment: .leading
                ) {

                    Capsule()
                        .fill(
                            .white.opacity(0.18)
                        )

                    Capsule()
                        .fill(
                            YogaTheme.mint
                        )
                        .frame(
                            width:
                                proxy.size.width
                                * progress
                        )
                }
            }
            .frame(
                height: 5
            )

            HStack {

                Text(
                    formattedTime(
                        currentTime
                    )
                )

                Spacer()

                Text(
                    formattedTime(
                        duration
                    )
                )
            }
            .font(
                .system(
                    size: 11,
                    weight: .semibold
                )
            )
            .foregroundStyle(
                .white.opacity(0.65)
            )
        }
    }

    // MARK: - Controls

    private var controls: some View {

        HStack {

            Spacer()

            Button {

                isPlaying.toggle()

            } label: {

                Image(
                    systemName:
                        isPlaying
                        ? "pause.fill"
                        : "play.fill"
                )
                .font(
                    .system(
                        size: 25,
                        weight: .bold
                    )
                )
                .foregroundStyle(.black)
                .frame(
                    width: 68,
                    height: 68
                )
                .background(
                    YogaTheme.mint,
                    in: Circle()
                )
            }

            Spacer()
        }
    }

    // MARK: - Formatter

    private func formattedTime(
        _ seconds: Double
    ) -> String {

        guard
            seconds.isFinite,
            seconds >= 0
        else {
            return "00:00"
        }

        let value =
            Int(seconds)

        let minutes =
            value / 60

        let seconds =
            value % 60

        return String(
            format:
                "%02d:%02d",
            minutes,
            seconds
        )
    }
}
