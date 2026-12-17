//
//  YogaHomeView.swift
//  YogaMotionPrototype
//
//  Created by Pankaj Rana on 23/08/26.
//

import SwiftUI

struct YogaHomeView: View {

    @StateObject private var viewModel = YogaHomeViewModel()
    @Namespace private var heroNamespace

    var body: some View {
        ZStack {

            // MARK: - Background
            homeBackground

            // MARK: - Floating Videos
            FloatingMasonryView(
                practices: viewModel.filteredPractices,
                namespace: heroNamespace,
                onTap: viewModel.show
            )
            .ignoresSafeArea()
            .opacity(viewModel.isShowingDetail ? 0 : 1)
            .scaleEffect(viewModel.isShowingDetail ? 0.985 : 1)
            .zIndex(0)

            // MARK: - Top Bar
            VStack(spacing: 0) {
                topBar
                    .padding(.top, 6)
                Spacer(minLength: 0)
                    .allowsHitTesting(false)
            }
            .opacity(viewModel.isShowingDetail ? 0 : 1)
            .zIndex(10)

            // MARK: - Floating Bottom Menu
            VStack {
                Spacer()
                bottomChrome
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
            }
            .opacity(viewModel.isShowingDetail ? 0 : 1)
            .zIndex(20)

            // MARK: - Detail
            if let practice = viewModel.selectedPractice,
               viewModel.isShowingDetail {

                YogaDetailView(
                    practice: practice,
                    allPractices: viewModel.practices,
                    selectedPractice: $viewModel.detailSelection,
                    namespace: heroNamespace,
                    onClose: viewModel.closeDetail
                )
                .zIndex(30)
            }
        }
        .task {
            await viewModel.loadVideosIfNeeded()
        }
    }

    // MARK: - Cinematic Background
    //
    // Uses the same visual family as DetailView:
    // subtle dark top
    // neutral middle
    // deep black bottom

    private var homeBackground: some View {
        ZStack {

            Color(
                red: 0.085,
                green: 0.085,
                blue: 0.09
            )

            LinearGradient(
                stops: [

                    .init(
                        color:
                            Color(
                                red: 0.15,
                                green: 0.15,
                                blue: 0.16
                            ),
                        location: 0.0
                    ),

                    .init(
                        color:
                            Color(
                                red: 0.11,
                                green: 0.11,
                                blue: 0.12
                            ),
                        location: 0.32
                    ),

                    .init(
                        color:
                            Color(
                                red: 0.07,
                                green: 0.07,
                                blue: 0.075
                            ),
                        location: 0.62
                    ),

                    .init(
                        color:
                            Color.black
                                .opacity(0.96),
                        location: 1.0
                    )
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // MARK: - Soft center light

            RadialGradient(
                stops: [

                    .init(
                        color:
                            Color.white
                                .opacity(0.075),
                        location: 0
                    ),

                    .init(
                        color:
                            Color.white
                                .opacity(0.025),
                        location: 0.40
                    ),

                    .init(
                        color:
                            .clear,
                        location: 1
                    )
                ],
                center: .center,
                startRadius: 20,
                endRadius: 420
            )

            // MARK: - Bottom cinematic vignette
            //
            // Similar feeling to referenceGradient
            // from YogaDetailView.

            LinearGradient(
                stops: [

                    .init(
                        color: .clear,
                        location: 0.45
                    ),

                    .init(
                        color:
                            .black
                                .opacity(0.12),
                        location: 0.62
                    ),

                    .init(
                        color:
                            .black
                                .opacity(0.42),
                        location: 0.80
                    ),

                    .init(
                        color:
                            .black
                                .opacity(0.80),
                        location: 1
                    )
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Spacer()

            AvatarView(
                name: "avatar_1"
            )
            .frame(
                width: 42,
                height: 42
            )
            .clipShape(
                Circle()
            )
            .overlay {

                Circle()
                    .stroke(
                        .white
                            .opacity(0.75),
                        lineWidth: 1.5
                    )
            }
            .shadow(
                color:
                    .black
                        .opacity(0.28),
                radius: 10,
                x: 0,
                y: 5
            )
        }
        .padding(
            .horizontal,
            18
        )
    }

    // MARK: - Floating Bottom Chrome

    private var bottomChrome: some View {

        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {

            HStack(
                spacing: 6
            ) {

                ForEach(
                    YogaCategory.allCases
                ) { category in

                    categoryItem(
                        category
                    )
                }
            }

            .padding(
                .horizontal,
                8
            )

            .padding(
                .vertical,
                8
            )
        }

        // MARK: Floating Glass Container

        .background {

            Capsule(
                style: .continuous
            )

            // Main glass surface
            .fill(
                .ultraThinMaterial
            )

            // Dark tint matching DetailView
            .overlay {

                Capsule()
                    .fill(
                        Color.black
                            .opacity(0.28)
                    )
            }

            // Fine upper highlight
            .overlay {

                Capsule()
                    .stroke(
                        LinearGradient(
                            stops: [

                                .init(
                                    color:
                                        .white
                                            .opacity(0.34),
                                    location: 0
                                ),

                                .init(
                                    color:
                                        .white
                                            .opacity(0.12),
                                    location: 0.45
                                ),

                                .init(
                                    color:
                                        .white
                                            .opacity(0.04),
                                    location: 1
                                )
                            ],
                            startPoint:
                                .topLeading,
                            endPoint:
                                .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        }

        .shadow(
            color:
                .black
                    .opacity(0.40),
            radius: 24,
            x: 0,
            y: 12
        )

        .shadow(
            color:
                .white
                    .opacity(0.04),
            radius: 2,
            x: 0,
            y: -1
        )
    }

    // MARK: - Category

    @ViewBuilder
    private func categoryItem(
        _ category: YogaCategory
    ) -> some View {

        let selected =
            viewModel.selectedCategory
            == category

        Button {

            withAnimation(
                .spring(
                    response: 0.38,
                    dampingFraction: 0.82
                )
            ) {

                viewModel
                    .selectedCategory =
                    category
            }

        } label: {

            Text(
                category.rawValue
            )

            .font(
                .system(
                    size: 13,
                    weight:
                        selected
                        ? .bold
                        : .semibold,
                    design: .rounded
                )
            )

            .foregroundStyle(
                selected
                ? .black
                : .white
                    .opacity(0.72)
            )

            .padding(
                .horizontal,
                17
            )

            .frame(
                height: 40
            )

            .background {

                if selected {

                    selectedPill

                } else {

                    clearPill
                }
            }
        }

        .buttonStyle(
            .plain
        )
    }

    // MARK: - Selected Pill

    private var selectedPill: some View {

        Capsule()

            .fill(
                LinearGradient(
                    colors: [

                        YogaTheme.mint,

                        YogaTheme.mint
                            .opacity(0.88)
                    ],
                    startPoint:
                        .topLeading,
                    endPoint:
                        .bottomTrailing
                )
            )

            .overlay {

                Capsule()
                    .stroke(
                        Color.white
                            .opacity(0.42),
                        lineWidth: 0.8
                    )
            }

            .shadow(
                color:
                    YogaTheme.mint
                        .opacity(0.22),
                radius: 10,
                x: 0,
                y: 5
            )
    }

    // MARK: - Unselected Pill

    private var clearPill: some View {

        Capsule()

            .fill(
                Color.white
                    .opacity(0.035)
            )

            .overlay {

                Capsule()

                    .stroke(
                        Color.white
                            .opacity(0.055),
                        lineWidth: 0.6
                    )
            }
    }
}
