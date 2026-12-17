import SwiftUI

enum YogaTheme {
    static let mint = Color(red: 0.70, green: 0.98, blue: 0.67)
    static let background = Color(red: 0.965, green: 0.97, blue: 0.96)

    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

extension View {
    func yogaShadow(radius: CGFloat = 18, y: CGFloat = 10) -> some View {
        shadow(color: .black.opacity(0.14), radius: radius, x: 0, y: y)
    }
}
