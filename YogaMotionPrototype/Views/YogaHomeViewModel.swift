import SwiftUI
import Combine

@MainActor
final class YogaHomeViewModel: ObservableObject {
    @Published var selectedCategory: YogaCategory = .all
    @Published var selectedPractice: YogaPractice?
    @Published var detailSelection: YogaPractice?
    @Published var isShowingDetail = false

    @Published private(set) var practices: [YogaPractice] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let api = PexelsAPIClient.shared

    var filteredPractices: [YogaPractice] {
        guard selectedCategory != .all else {
            return practices
        }

        let filtered = practices.filter {
            $0.category == selectedCategory
        }

        return filtered.isEmpty ? practices : filtered
    }

    func loadVideosIfNeeded() async {
        guard practices.isEmpty else { return }
        await loadVideos()
    }

    func loadVideos() async {
        isLoading = true
        errorMessage = nil

        do {
            let videos = try await api.fetchYogaVideos(
                page: 1,
                perPage: 20
            )

            practices = videos.enumerated().compactMap { index, video in
                guard let url = video.preferredVideoURL else {
                    return nil
                }

                return YogaPractice(
                    id: video.id,
                    title: titles[index % titles.count],
                    instructor: video.user.name,
                    instructorAvatar: "avatar_\((index % 7) + 1)",
                    duration: max(video.duration, 1),
                    dateLabel: dateLabel(for: index),
                    category: categories[index % categories.count],
                    videoURL: url,
                    thumbnailURL: video.image,
                    summary: summaries[index % summaries.count]
                )
            }

            // Warm only the same small set of videos used by the existing
            // animated home lanes. No extra players are created here.
            VideoAssetCache.shared.prefetch(
                Array(practices.prefix(7)).map(\.videoURL)
            )
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Pexels load error:", error.localizedDescription)
        }

        isLoading = false
    }

    // Existing detail behavior is preserved.
    func show(_ practice: YogaPractice) {
        selectedPractice = practice
        detailSelection = practice

        withAnimation(.spring(response: 0.72, dampingFraction: 0.88)) {
            isShowingDetail = true
        }
    }

    func closeDetail() {
        withAnimation(.spring(response: 0.68, dampingFraction: 0.90)) {
            isShowingDetail = false
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(650))
            selectedPractice = nil
            detailSelection = nil
        }
    }

    private let categories: [YogaCategory] = [
        .yoga,
        .meditation,
        .psychology,
        .walk
    ]

    private let titles = [
        "Karma\nYoga",
        "Practice\nShamatha",
        "Morning\nStillness",
        "Open\nHeart",
        "Reset\nYour Mind",
        "Slow\nFlow",
        "Mindful\nWalk",
        "Inner\nPeace",
        "Power\nYoga",
        "Calm\nMind",
        "Sunrise\nFlow",
        "Deep\nBreathing",
        "Evening\nRelease",
        "Clear\nThoughts",
        "Nature\nWalk",
        "Balance\nFlow",
        "Quiet\nSpace",
        "Body\nAwareness",
        "Energy\nFlow",
        "Peaceful\nJourney"
    ]

    private let summaries = [
        "A focused yoga practice designed to strengthen the body and settle the mind.",
        "A quiet breath-led practice designed to settle attention and create space in the mind.",
        "Start slowly with breath, posture and a gentle guided body scan.",
        "A gentle flow focused on shoulders, chest and calm rhythmic breathing.",
        "A guided reset for moments when your attention feels scattered.",
        "Slow movement, soft transitions and breath-led mobility.",
        "A mindful walking session to reconnect attention with the present moment."
    ]

    private func dateLabel(for index: Int) -> String {
        let day = ((index * 3) % 28) + 1
        let month = ((index / 8) % 12) + 1
        return String(format: "%02d/%02d", day, month)
    }
}
