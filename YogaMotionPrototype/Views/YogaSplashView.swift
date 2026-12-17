//
//  YogaSplashView.swift
//  YogaMotionPrototype
//
//  Created by Pankaj Rana on 11/09/26.
//

import SwiftUI
internal import AVFoundation

struct YogaSplashView: View {

    let onFinished: () -> Void

    @State private var showContent = false
    @State private var cardOneOffset: CGFloat = 35
    @State private var cardTwoOffset: CGFloat = -25
    @State private var cardsVisible = false
    @State private var buttonPressed = false

    var body: some View {
        ZStack {

            // MARK: - Fullscreen Background

            backgroundMedia

            // MARK: - Cinematic Overlay

            cinematicOverlay

            // MARK: - Main Content

            VStack(spacing: 0) {

                headline

                Spacer()
                    .frame(height: 20)
                floatingStats

                Spacer()

                pageIndicator
                    .padding(.bottom, 22)

                exploreButton
                    .padding(.horizontal, 22)
                    .padding(.bottom, 14)
            }
            .safeAreaPadding(.top, 28)
            .safeAreaPadding(.bottom, 8)
        }
        .ignoresSafeArea()
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Background

    private var backgroundMedia: some View {
        ZStack {

            Color.black

            // Use one of your existing videos.
            // video1 works well as the splash background.

            LoopingVideoView(
                videoURL: splashVideoURL,
                thumbnailURL: nil,
                gravity: .resizeAspectFill,
                isMuted: true,
                autoplay: true,
                playbackRate: 0.72
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private var splashVideoURL: URL {

        guard let url = Bundle.main.url(
            forResource: "video1",
            withExtension: "mp4",
            subdirectory: "Videos"
        ) else {

            // Change this fallback if your Videos folder
            // isn't added as a folder reference.

            return Bundle.main.url(
                forResource: "video1",
                withExtension: "mp4"
            )!
        }

        return url
    }

    // MARK: - Overlay

    private var cinematicOverlay: some View {
        ZStack {

            // Warm/dark cinematic tone

            LinearGradient(
                stops: [

                    .init(
                        color: .black.opacity(0.40),
                        location: 0
                    ),

                    .init(
                        color: .black.opacity(0.10),
                        location: 0.28
                    ),

                    .init(
                        color: .clear,
                        location: 0.50
                    ),

                    .init(
                        color: .black.opacity(0.16),
                        location: 0.67
                    ),

                    .init(
                        color: .black.opacity(0.84),
                        location: 1
                    )
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Subtle warm glow like your reference

            LinearGradient(
                colors: [
                    Color.orange.opacity(0.13),
                    Color.clear,
                    Color.black.opacity(0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Mint glow tying splash to the rest of your app

            RadialGradient(
                colors: [
                    YogaTheme.mint.opacity(0.09),
                    .clear
                ],
                center: .bottomTrailing,
                startRadius: 20,
                endRadius: 420
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Headline

    private var headline: some View {
        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            Text("MINDFUL PRACTICE")
                .font(
                    .system(
                        size: 11,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .tracking(2.5)
                .foregroundStyle(
                    YogaTheme.mint
                )

            Text("Mindful\nMovement,\nMade Simple")
                .font(
                    .system(
                        size: 41,
                        weight: .heavy,
                        design: .rounded
                    )
                )
                .tracking(-1.5)
                .lineSpacing(-3)
                .foregroundStyle(.white)

            Text(
                "Find your rhythm with guided yoga, meditation and mindful movement."
            )
            .font(
                .system(
                    size: 13,
                    weight: .medium,
                    design: .rounded
                )
            )
            .lineSpacing(3)
            .foregroundStyle(
                .white.opacity(0.64)
            )
            .frame(
                maxWidth: 300,
                alignment: .leading
            )
            .padding(.top, 4)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(.horizontal, 25)

        // Push title down
        .padding(.top, 62)

        .opacity(showContent ? 1 : 0)
        .offset(
            y: showContent ? 0 : -18
        )
    }

    // MARK: - Floating Stats

    private var floatingStats: some View {
        ZStack {

            statCard(
                icon: "figure.mind.and.body",
                value: "20+",
                title: "Practices",
                subtitle: "Yoga • Flow • Stretch",
                detail: "New sessions added weekly"
            )
            .rotationEffect(
                .degrees(-6)
            )
            .offset(
                x: -102,
                y: cardOneOffset
            )

            statCard(
                icon: "leaf.fill",
                value: "10K+",
                title: "Mindful Minutes",
                subtitle: "Meditation • Breath",
                detail: "Build a calmer daily rhythm"
            )
            .rotationEffect(
                .degrees(7)
            )
            .offset(
                x: 104,
                y: cardTwoOffset
            )
        }
        .frame(height: 285)
        .opacity(cardsVisible ? 1 : 0)
        .scaleEffect(
            cardsVisible ? 1 : 0.84
        )
    }

    // MARK: - Glass Card

    private func statCard(
        icon: String,
        value: String,
        title: String,
        subtitle: String,
        detail: String
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 8
        ) {

            ZStack {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .fill(
                    YogaTheme.mint
                        .opacity(0.12)
                )
                .frame(
                    width: 64,
                    height: 64
                )

                Image(
                    systemName: icon
                )
                .font(
                    .system(
                        size: 28,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    YogaTheme.mint
                )
            }

            Spacer()

            Text(value)
                .font(
                    .system(
                        size: 30,
                        weight: .heavy,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white)

            Text(title)
                .font(
                    .system(
                        size: 14,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white)

            Text(subtitle)
                .font(
                    .system(
                        size: 10,
                        weight: .semibold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.58)
                )

            Text(detail)
                .font(
                    .system(
                        size: 9,
                        weight: .medium,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.40)
                )
                .lineLimit(2)
        }
        .padding(18)
        .frame(
            width: 165,
            height: 205
        )
        .background {

            RoundedRectangle(
                cornerRadius: 30,
                style: .continuous
            )
            .fill(
                .ultraThinMaterial
            )
        }
        .overlay {

            RoundedRectangle(
                cornerRadius: 30,
                style: .continuous
            )
            .stroke(
                LinearGradient(
                    colors: [
                        .white.opacity(0.34),
                        .white.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
        }
        .shadow(
            color: .black.opacity(0.28),
            radius: 22,
            x: 0,
            y: 12
        )
    }

    // MARK: - Page Indicator

    private var pageIndicator: some View {
        HStack(spacing: 7) {

            Capsule()
                .fill(
                    .white.opacity(0.30)
                )
                .frame(
                    width: 18,
                    height: 4
                )

            Capsule()
                .fill(
                    YogaTheme.mint
                )
                .frame(
                    width: 28,
                    height: 4
                )

            Capsule()
                .fill(
                    .white.opacity(0.30)
                )
                .frame(
                    width: 18,
                    height: 4
                )
        }
        .opacity(showContent ? 1 : 0)
    }

    // MARK: - CTA

    private var exploreButton: some View {
        Button {

            guard !buttonPressed else {
                return
            }

            buttonPressed = true

            withAnimation(
                .easeInOut(duration: 0.32)
            ) {
                showContent = false
                cardsVisible = false
            }

            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.24
            ) {
                onFinished()
            }

        } label: {

            HStack(spacing: 12) {

                VStack(
                    alignment: .leading,
                    spacing: 2
                ) {

                    Text("Begin your practice")
                        .font(
                            .system(
                                size: 16,
                                weight: .bold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.white)

                    Text("Explore mindful sessions")
                        .font(
                            .system(
                                size: 10,
                                weight: .medium,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            .white.opacity(0.48)
                        )
                }

                Spacer()

                ZStack {

                    Circle()
                        .fill(
                            YogaTheme.mint
                        )
                        .frame(
                            width: 54,
                            height: 54
                        )
                        .shadow(
                            color:
                                YogaTheme.mint
                                    .opacity(0.30),
                            radius: 15,
                            x: 0,
                            y: 7
                        )

                    Image(
                        systemName: "arrow.up.right"
                    )
                    .font(
                        .system(
                            size: 18,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(.black)
                }
            }
            .padding(.leading, 22)
            .padding(.trailing, 6)
            .frame(height: 66)
            .background {

                Capsule()
                    .fill(
                        .ultraThinMaterial
                    )
            }
            .overlay {

                Capsule()
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.28),
                                .white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(
                color:
                    .black.opacity(0.30),
                radius: 24,
                x: 0,
                y: 12
            )
        }
        .buttonStyle(.plain)
        .opacity(
            showContent
            ? 1
            : 0
        )
        .offset(
            y:
                showContent
                ? 0
                : 24
        )
    }
    // MARK: - Animation

    private func startAnimations() {

        withAnimation(
            .easeOut(duration: 0.75)
        ) {
            showContent = true
        }

        withAnimation(
            .spring(
                response: 0.85,
                dampingFraction: 0.74
            )
            .delay(0.20)
        ) {
            cardsVisible = true
        }

        // Floating card motion

        withAnimation(
            .easeInOut(duration: 3.2)
            .repeatForever(
                autoreverses: true
            )
        ) {
            cardOneOffset = 5
        }

        withAnimation(
            .easeInOut(duration: 3.8)
            .repeatForever(
                autoreverses: true
            )
        ) {
            cardTwoOffset = 12
        }
    }
}
