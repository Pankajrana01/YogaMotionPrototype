//
//  YogaCompletionView.swift
//  YogaMotionPrototype
//
//  Created by Pankaj Rana on 11/09/26.
//

import SwiftUI

struct YogaCompletionView: View {

    let practice: YogaPractice
    let watchedSeconds: Double

    let onDone: () -> Void
    let onRepeat: () -> Void

    @State private var selectedMood: Mood?
    @State private var showContent = false

    enum Mood: String, CaseIterable, Identifiable {
        case calm = "Calm"
        case refreshed = "Refreshed"
        case focused = "Focused"
        case relaxed = "Relaxed"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .calm:
                return "leaf.fill"

            case .refreshed:
                return "sparkles"

            case .focused:
                return "scope"

            case .relaxed:
                return "wind"
            }
        }
    }

    var body: some View {
        ZStack {

            background

            VStack(spacing: 0) {

                Spacer()

                completionIcon

                Spacer()
                    .frame(height: 24)

                Text("Practice Complete")
                    .font(
                        .system(
                            size: 34,
                            weight: .heavy,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(.white)

                Text(
                    practice.title
                        .replacingOccurrences(
                            of: "\n",
                            with: " "
                        )
                )
                .font(
                    .system(
                        size: 15,
                        weight: .semibold,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.55)
                )
                .padding(.top, 6)

                Spacer()
                    .frame(height: 30)

                sessionSummary

                Spacer()
                    .frame(height: 34)

                moodSection

                Spacer()

                actionButtons
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
            .padding(.bottom, 16)
            .safeAreaPadding(.bottom, 8)
            .opacity(
                showContent
                ? 1
                : 0
            )
            .scaleEffect(
                showContent
                ? 1
                : 0.96
            )
        }
        .ignoresSafeArea()
        .onAppear {

            withAnimation(
                .spring(
                    response: 0.65,
                    dampingFraction: 0.82
                )
            ) {
                showContent = true
            }
        }
    }

    // MARK: - Background

    private var background: some View {

        ZStack {

            Color.black

            LinearGradient(
                stops: [

                    .init(
                        color:
                            Color(
                                red: 0.10,
                                green: 0.11,
                                blue: 0.11
                            ),
                        location: 0
                    ),

                    .init(
                        color:
                            Color(
                                red: 0.05,
                                green: 0.055,
                                blue: 0.055
                            ),
                        location: 0.55
                    ),

                    .init(
                        color:
                            Color.black,
                        location: 1
                    )
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [
                    YogaTheme.mint
                        .opacity(0.16),
                    .clear
                ],
                center: .top,
                startRadius: 10,
                endRadius: 420
            )
        }
    }

    // MARK: - Completion Icon

    private var completionIcon: some View {

        ZStack {

            Circle()
                .fill(
                    YogaTheme.mint
                        .opacity(0.12)
                )
                .frame(
                    width: 130,
                    height: 130
                )

            Circle()
                .stroke(
                    YogaTheme.mint
                        .opacity(0.28),
                    lineWidth: 1
                )
                .frame(
                    width: 108,
                    height: 108
                )

            Circle()
                .fill(
                    YogaTheme.mint
                )
                .frame(
                    width: 76,
                    height: 76
                )
                .shadow(
                    color:
                        YogaTheme.mint
                        .opacity(0.30),
                    radius: 22,
                    x: 0,
                    y: 10
                )

            Image(
                systemName:
                    "checkmark"
            )
            .font(
                .system(
                    size: 30,
                    weight: .black
                )
            )
            .foregroundStyle(.black)
        }
    }

    // MARK: - Summary

    private var sessionSummary: some View {

        HStack(spacing: 12) {

            summaryCard(
                icon: "clock.fill",
                value:
                    formattedTime(
                        watchedSeconds
                    ),
                title: "Time"
            )

            summaryCard(
                icon: "play.fill",
                value: "100%",
                title: "Completed"
            )

            summaryCard(
                icon: "flame.fill",
                value: "1",
                title: "Session"
            )
        }
    }

    private func summaryCard(
        icon: String,
        value: String,
        title: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(
                systemName:
                    icon
            )
            .font(
                .system(
                    size: 15,
                    weight: .bold
                )
            )
            .foregroundStyle(
                YogaTheme.mint
            )

            Text(value)
                .font(
                    .system(
                        size: 17,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white)

            Text(title)
                .font(
                    .system(
                        size: 10,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.48)
                )
        }
        .frame(
            maxWidth: .infinity
        )
        .frame(height: 104)
        .background(
            .ultraThinMaterial,
            in:
                RoundedRectangle(
                    cornerRadius: 22,
                    style: .continuous
                )
        )
        .overlay {

            RoundedRectangle(
                cornerRadius: 22,
                style: .continuous
            )
            .stroke(
                .white.opacity(0.08),
                lineWidth: 1
            )
        }
    }

    // MARK: - Mood

    private var moodSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Text(
                "How do you feel?"
            )
            .font(
                .system(
                    size: 18,
                    weight: .bold,
                    design: .rounded
                )
            )
            .foregroundStyle(.white)

            HStack(spacing: 10) {

                ForEach(
                    Mood.allCases
                ) { mood in

                    moodButton(
                        mood
                    )
                }
            }
        }
    }

    private func moodButton(
        _ mood: Mood
    ) -> some View {

        let selected =
            selectedMood == mood

        return Button {

            withAnimation(
                .spring(
                    response: 0.30,
                    dampingFraction: 0.78
                )
            ) {

                selectedMood =
                    mood
            }

        } label: {

            VStack(spacing: 8) {

                Image(
                    systemName:
                        mood.icon
                )
                .font(
                    .system(
                        size: 18,
                        weight: .semibold
                    )
                )

                Text(
                    mood.rawValue
                )
                .font(
                    .system(
                        size: 10,
                        weight: .semibold
                    )
                )
            }
            .foregroundStyle(
                selected
                ? Color.black
                : Color.white.opacity(0.72)
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(height: 72)
            .background {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .fill(
                    selected
                    ? YogaTheme.mint
                    : Color.white.opacity(0.055)
                )
            }
            .overlay {

                RoundedRectangle(
                    cornerRadius: 18,
                    style: .continuous
                )
                .stroke(
                    selected
                    ? .white.opacity(0.42)
                    : .white.opacity(0.07),
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Actions

    private var actionButtons: some View {

        VStack(spacing: 10) {

            Button {

                onDone()

            } label: {

                Text("Done")
                    .font(
                        .system(
                            size: 17,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(.black)
                    .frame(
                        maxWidth: .infinity
                    )
                    .frame(height: 54)
                    .background(
                        YogaTheme.mint,
                        in: Capsule()
                    )
            }
            .buttonStyle(.plain)

            Button {

                onRepeat()

            } label: {

                Text("Practice Again")
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(0.72)
                    )
                    .frame(
                        maxWidth: .infinity
                    )
                    .frame(height: 48)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Time

    private func formattedTime(
        _ seconds: Double
    ) -> String {

        guard
            seconds.isFinite,
            seconds >= 0
        else {
            return "00:00"
        }

        let total =
            Int(seconds)

        let minutes =
            total / 60

        let seconds =
            total % 60

        return String(
            format:
                "%02d:%02d",
            minutes,
            seconds
        )
    }
}
