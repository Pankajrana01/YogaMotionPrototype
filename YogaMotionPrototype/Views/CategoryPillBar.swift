import SwiftUI

struct CategoryPillBar: View {
    @Binding var selection: YogaCategory

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(YogaCategory.allCases) { category in
                    Button {
                        withAnimation(.snappy(duration: 0.42, extraBounce: 0.08)) {
                            selection = category
                        }
                    } label: {
                        Text(category.rawValue)
                            .font(YogaTheme.body(13, weight: .semibold))
                            .foregroundStyle(
                                selection == category
                                ? .black
                                : .white.opacity(0.84)
                            )
                            .padding(.horizontal, 17)
                            .frame(height: 43)
                            .background {
                                Capsule()
                                    .fill(
                                        selection == category
                                        ? YogaTheme.mint
                                        : Color.white.opacity(0.12)
                                    )
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
        }
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black, location: 0.05),
                    .init(color: .black, location: 0.95),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
}
