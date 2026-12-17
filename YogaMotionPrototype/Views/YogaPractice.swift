import Foundation

enum YogaCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case yoga = "Yoga"
    case meditation = "Meditation"
    case psychology = "Psychology"
    case walk = "Walk"

    var id: String { rawValue }
}

struct YogaPractice: Identifiable, Equatable {
    let id: Int
    let title: String
    let instructor: String
    let instructorAvatar: String
    let duration: Int
    let dateLabel: String
    let category: YogaCategory

    // Only this source changed from the previous project:
    // local videoName -> remote Pexels video URL.
    let videoURL: URL
    let thumbnailURL: URL?

    let summary: String
}
