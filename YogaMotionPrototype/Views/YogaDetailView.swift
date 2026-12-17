import SwiftUI
internal import AVFoundation

struct YogaDetailView: View {

    let practice: YogaPractice
    let allPractices: [YogaPractice]
    @Binding var selectedPractice: YogaPractice?
    let namespace: Namespace.ID
    let onClose: () -> Void

    @State private var restartToken = 0
    @State private var contentVisible = false
    @State private var soundEnabled = false

    // MARK: - Session

    @State private var showSession = false

    private var current: YogaPractice {
        selectedPractice ?? practice
    }

    var body: some View {
        ZStack {

            // MARK: - Background

            Color.black
                .ignoresSafeArea()

            // MARK: - Full Screen Selected Video

            fullScreenVideo
                .ignoresSafeArea()
                .zIndex(0)
                .allowsHitTesting(false)

            // MARK: - Cinematic Overlay

            referenceGradient
                .ignoresSafeArea()
                .zIndex(1)
                .allowsHitTesting(false)

            // MARK: - Bottom Information

            bottomContent
                .zIndex(20)
        }

        // MARK: - Navigation Bar

        .safeAreaInset(
            edge: .top,
            spacing: 0
        ) {
            topNavigationBar
                .opacity(
                    contentVisible
                    ? 1
                    : 0
                )
        }

        // MARK: - Yoga Session

        .fullScreenCover(
            isPresented: $showSession
        ) {

            YogaSessionView(
                practice: current
            ) {

                showSession = false
            }
        }

        .onAppear {

            restartToken += 1

            prefetchAroundCurrent()

            withAnimation(
                .easeOut(
                    duration: 0.28
                )
            ) {

                contentVisible = true
            }
        }

        .onChange(
            of: current.id
        ) { _, _ in

            soundEnabled = false

            restartToken += 1

            prefetchAroundCurrent()
        }
    }

    // MARK: - Full Screen Video

    private var fullScreenVideo: some View {

        GeometryReader { proxy in

            LoopingVideoView(
                videoURL: current.videoURL,
                thumbnailURL: current.thumbnailURL,
                gravity: .resizeAspectFill,
                isMuted: !soundEnabled,
                autoplay: true,
                playbackRate: 1.0,
                restartToken: restartToken
            )

            .id(
                current.id
            )

            .frame(
                width:
                    proxy.size.width,
                height:
                    proxy.size.height
            )

            .clipped()
        }

        .ignoresSafeArea()
    }

    // MARK: - Gradient

    private var referenceGradient: some View {

        LinearGradient(
            stops: [

                .init(
                    color:
                        .black.opacity(0.07),
                    location:
                        0.00
                ),

                .init(
                    color:
                        .clear,
                    location:
                        0.35
                ),

                .init(
                    color:
                        .black.opacity(0.08),
                    location:
                        0.52
                ),

                .init(
                    color:
                        .black.opacity(0.38),
                    location:
                        0.72
                ),

                .init(
                    color:
                        .black.opacity(0.84),
                    location:
                        1.00
                )
            ],
            startPoint:
                .top,
            endPoint:
                .bottom
        )
    }

    // MARK: - Navigation Bar

    private var topNavigationBar: some View {

        HStack {

            Button {

                onClose()

            } label: {

                Image(
                    systemName:
                        "chevron.left"
                )
                .font(
                    .system(
                        size: 18,
                        weight: .bold
                    )
                )
                .foregroundStyle(
                    .white
                )
                .frame(
                    width: 44,
                    height: 44
                )
                .background {

                    Circle()
                        .fill(
                            .ultraThinMaterial
                        )
                        .overlay {

                            Circle()
                                .fill(
                                    Color.black
                                        .opacity(0.14)
                                )
                        }
                        .overlay {

                            Circle()
                                .stroke(
                                    .white.opacity(
                                        0.20
                                    ),
                                    lineWidth: 1
                                )
                        }
                }
                .contentShape(
                    Circle()
                )
            }

            .buttonStyle(
                .plain
            )

            .accessibilityLabel(
                "Back"
            )

            Spacer()

            AvatarView(
                name:
                    current
                        .instructorAvatar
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
                        .white.opacity(
                            0.88
                        ),
                        lineWidth:
                            1.5
                    )
            }

            .shadow(
                color:
                    .black.opacity(
                        0.22
                    ),
                radius:
                    8,
                x:
                    0,
                y:
                    4
            )
        }

        .padding(
            .horizontal,
            18
        )

        .padding(
            .vertical,
            8
        )
    }

    // MARK: - Bottom Content

    private var bottomContent: some View {

        VStack(
            spacing: 0
        ) {

            Spacer(
                minLength: 0
            )
            .allowsHitTesting(
                false
            )

            referenceInformation

                .padding(
                    .horizontal,
                    24
                )

                .padding(
                    .bottom,
                    12
                )

            thumbnailRail

                .frame(
                    height:
                        112
                )

                .padding(
                    .bottom,
                    8
                )
        }

        .opacity(
            contentVisible
            ? 1
            : 0
        )
    }

    // MARK: - Information

    private var referenceInformation: some View {

        VStack(
            alignment:
                .leading,
            spacing:
                10
        ) {

            instructorRow

            Text(
                current.title
            )

            .font(
                YogaTheme.display(
                    42,
                    weight:
                        .heavy
                )
            )

            .tracking(
                -1.4
            )

            .foregroundStyle(
                .white
            )

            .lineSpacing(
                -6
            )

            .fixedSize(
                horizontal:
                    false,
                vertical:
                    true
            )

            .contentTransition(
                .opacity
            )

            Text(
                current.summary
            )

            .font(
                YogaTheme.body(
                    13,
                    weight:
                        .semibold
                )
            )

            .foregroundStyle(
                .white.opacity(
                    0.69
                )
            )

            .lineLimit(
                2
            )

            .lineSpacing(
                3
            )

            .frame(
                maxWidth:
                    330,
                alignment:
                    .leading
            )

            .contentTransition(
                .opacity
            )

            controlsRow

                .padding(
                    .top,
                    5
                )
        }

        .frame(
            maxWidth:
                .infinity,
            alignment:
                .leading
        )
    }

    // MARK: - Instructor

    private var instructorRow: some View {

        HStack(
            spacing:
                9
        ) {

            AvatarView(
                name:
                    current
                        .instructorAvatar
            )

            .frame(
                width:
                    32,
                height:
                    32
            )

            .clipShape(
                Circle()
            )

            .overlay {

                Circle()

                    .stroke(
                        .white.opacity(
                            0.45
                        ),
                        lineWidth:
                            1
                    )
            }

            VStack(
                alignment:
                    .leading,
                spacing:
                    1
            ) {

                Text(
                    "Our instructor"
                )

                .font(
                    YogaTheme.body(
                        11,
                        weight:
                            .medium
                    )
                )

                .foregroundStyle(
                    .white.opacity(
                        0.58
                    )
                )

                Text(
                    current.instructor
                )

                .font(
                    YogaTheme.body(
                        15,
                        weight:
                            .bold
                    )
                )

                .foregroundStyle(
                    .white
                )

                .lineLimit(
                    1
                )
            }
        }
    }

    // MARK: - Control Row

    private var controlsRow: some View {

        HStack(
            spacing:
                8
        ) {

            metric(
                icon:
                    "clock",
                top:
                    "Time",
                bottom:
                    "\(current.duration) min"
            )

            Spacer(
                minLength:
                    4
            )

            // MARK: Start Session

            Button {

                showSession = true

            } label: {

                HStack(
                    spacing:
                        8
                ) {

                    Image(
                        systemName:
                            "play.fill"
                    )

                    .font(
                        .system(
                            size:
                                13,
                            weight:
                                .black
                        )
                    )

                    .foregroundStyle(
                        .black
                    )

                    .frame(
                        width:
                            34,
                        height:
                            34
                    )

                    .background(
                        .black.opacity(
                            0.08
                        ),
                        in:
                            Circle()
                    )

                    Text(
                        "Start"
                    )

                    .font(
                        YogaTheme.display(
                            18,
                            weight:
                                .bold
                        )
                    )

                    .foregroundStyle(
                        .black
                    )
                }

                .padding(
                    .leading,
                    6
                )

                .padding(
                    .trailing,
                    16
                )

                .frame(
                    height:
                        48
                )

                .background(
                    YogaTheme.mint,
                    in:
                        Capsule()
                )

                .shadow(
                    color:
                        YogaTheme.mint
                            .opacity(
                                0.22
                            ),
                    radius:
                        12,
                    x:
                        0,
                    y:
                        6
                )
            }

            .buttonStyle(
                .plain
            )

            Spacer(
                minLength:
                    4
            )

            metric(
                icon:
                    "calendar",
                top:
                    "Date",
                bottom:
                    current.dateLabel
            )
        }
    }

    // MARK: - Metric

    private func metric(
        icon: String,
        top: String,
        bottom: String
    ) -> some View {

        HStack(
            spacing:
                6
        ) {

            Image(
                systemName:
                    icon
            )

            .font(
                .system(
                    size:
                        15,
                    weight:
                        .semibold
                )
            )

            .foregroundStyle(
                .white
            )

            .frame(
                width:
                    30,
                height:
                    30
            )

            .overlay {

                Circle()

                    .stroke(
                        .white.opacity(
                            0.75
                        ),
                        lineWidth:
                            1.3
                    )
            }

            VStack(
                alignment:
                    .leading,
                spacing:
                    0
            ) {

                Text(
                    top
                )

                .font(
                    YogaTheme.body(
                        9,
                        weight:
                            .semibold
                    )
                )

                .foregroundStyle(
                    .white.opacity(
                        0.52
                    )
                )

                Text(
                    bottom
                )

                .font(
                    YogaTheme.body(
                        11,
                        weight:
                            .bold
                    )
                )

                .foregroundStyle(
                    .white
                )

                .lineLimit(
                    1
                )
            }
        }
    }

    // MARK: - Thumbnail Rail

    private var thumbnailRail: some View {

        ScrollViewReader { scrollProxy in

            ScrollView(
                .horizontal,
                showsIndicators:
                    false
            ) {

                LazyHStack(
                    spacing:
                        -8
                ) {

                    ForEach(
                        allPractices
                    ) { item in

                        thumbnailCard(
                            item
                        )

                        .id(
                            item.id
                        )
                    }
                }

                .padding(
                    .horizontal,
                    30
                )

                .frame(
                    height:
                        108
                )
            }

            .onAppear {

                DispatchQueue
                    .main
                    .async {

                        scrollProxy
                            .scrollTo(
                                current.id,
                                anchor:
                                    .center
                            )
                    }
            }

            .onChange(
                of:
                    current.id
            ) { _, newID in

                withAnimation(
                    .spring(
                        response:
                            0.42,
                        dampingFraction:
                            0.88
                    )
                ) {

                    scrollProxy
                        .scrollTo(
                            newID,
                            anchor:
                                .center
                        )
                }
            }
        }
    }

    // MARK: - Thumbnail

    private func thumbnailCard(
        _ item: YogaPractice
    ) -> some View {

        let selected =
            current.id
            == item.id

        return Button {

            if selected {

                restartToken += 1

                return
            }

            soundEnabled =
                false

            withAnimation(
                .spring(
                    response:
                        0.42,
                    dampingFraction:
                        0.88
                )
            ) {

                selectedPractice =
                    item
            }

        } label: {

            CachedRemoteImage(
                url:
                    item.thumbnailURL
            )

            .frame(
                width:
                    selected
                    ? 92
                    : 70,
                height:
                    selected
                    ? 104
                    : 82
            )

            .clipped()

            .clipShape(
                RoundedRectangle(
                    cornerRadius:
                        selected
                        ? 16
                        : 13,
                    style:
                        .continuous
                )
            )

            .overlay {

                RoundedRectangle(
                    cornerRadius:
                        selected
                        ? 16
                        : 13,
                    style:
                        .continuous
                )

                .stroke(
                    .white.opacity(
                        selected
                        ? 0.72
                        : 0.18
                    ),
                    lineWidth:
                        selected
                        ? 1.4
                        : 0.7
                )
            }

            .shadow(
                color:
                    .black.opacity(
                        selected
                        ? 0.30
                        : 0.17
                    ),
                radius:
                    selected
                    ? 12
                    : 5,
                x:
                    0,
                y:
                    5
            )
        }

        .buttonStyle(
            .plain
        )

        .zIndex(
            selected
            ? 100
            : 1
        )
    }

    // MARK: - Prefetch

    private func prefetchAroundCurrent() {

        guard
            !allPractices.isEmpty
        else {
            return
        }

        guard
            let index =
                allPractices
                    .firstIndex(
                        where: {
                            $0.id
                            == current.id
                        }
                    )
        else {

            VideoAssetCache
                .shared
                .prefetch(
                    [
                        current.videoURL
                    ]
                )

            return
        }

        let indexes = [
            index,
            index + 1,
            index - 1,
            index + 2,
            index - 2
        ]

        .filter {
            allPractices
                .indices
                .contains(
                    $0
                )
        }

        VideoAssetCache
            .shared
            .prefetch(

                indexes.map {

                    allPractices[
                        $0
                    ]
                    .videoURL
                }
            )
    }
}
