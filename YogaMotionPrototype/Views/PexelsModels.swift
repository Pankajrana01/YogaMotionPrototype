import Foundation

struct PexelsVideoResponse: Decodable {
    let videos: [PexelsVideo]
}

struct PexelsVideo: Decodable, Identifiable {
    let id: Int
    let duration: Int
    let image: URL
    let user: PexelsUser
    let videoFiles: [PexelsVideoFile]

    enum CodingKeys: String, CodingKey {
        case id
        case duration
        case image
        case user
        case videoFiles = "video_files"
    }
}

struct PexelsUser: Decodable {
    let name: String
}

struct PexelsVideoFile: Decodable {
    let quality: String
    let fileType: String
    let width: Int?
    let height: Int?
    let link: URL

    enum CodingKeys: String, CodingKey {
        case quality
        case width
        case height
        case link
        case fileType = "file_type"
    }
}

extension PexelsVideo {

    var preferredVideoURL: URL? {

        let mp4Files = videoFiles.filter {
            $0.fileType.lowercased().contains("mp4")
        }

        let portraitFiles = mp4Files.filter {

            guard
                let width = $0.width,
                let height = $0.height
            else {
                return false
            }

            return height >= width
        }

        let candidates = portraitFiles.isEmpty
            ? mp4Files
            : portraitFiles

        let optimizedFiles = candidates
            .filter {
                ($0.width ?? 0) <= 1080
            }
            .sorted {
                ($0.width ?? 0)
                >
                ($1.width ?? 0)
            }

        if let best = optimizedFiles.first {
            return best.link
        }

        return candidates
            .sorted {
                ($0.width ?? 0)
                >
                ($1.width ?? 0)
            }
            .first?
            .link
    }
}
