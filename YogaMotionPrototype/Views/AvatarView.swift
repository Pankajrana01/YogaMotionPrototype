import SwiftUI
import UIKit

struct AvatarView: View {
    let name: String

    var body: some View {
        Group {
            if let image = UIImage(named: name) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [.white.opacity(0.95), .gray.opacity(0.45)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: "person.fill")
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
    }
}
