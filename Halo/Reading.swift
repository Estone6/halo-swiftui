import SwiftUI

/// The big thin temperature and the one line under it.
struct Reading: View {
    var degrees: Int
    var line: String
    @ScaledMetric(relativeTo: .largeTitle) private var scaled = 108.0

    var body: some View {
        let size = min(scaled, 136)
        VStack(spacing: 2) {
            Text("\(degrees)")
                .font(.system(size: size, weight: .thin))
                .tracking(-4)
                .contentTransition(.numericText(value: Double(degrees)))
                // Hung outside, so the number itself sits in the middle.
                .overlay(alignment: .topTrailing) {
                    Text("°")
                        .font(.system(size: size, weight: .thin))
                        .alignmentGuide(.trailing) { $0[.leading] }
                }
                .frame(height: size * 0.92)
            Text(line)
                .font(.title3.weight(.medium))
                .foregroundStyle(.secondary)
                .contentTransition(.opacity)
        }
        .animation(.smooth(duration: 0.35), value: degrees)
        .animation(.smooth(duration: 0.35), value: line)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(degrees) degrees. \(line)")
    }
}

extension UIColor {
    static let lightPage = UIColor(red: 0.969, green: 0.973, blue: 0.980, alpha: 1)
    static let darkPage = UIColor(red: 0.035, green: 0.043, blue: 0.063, alpha: 1)
}

extension Color {
    static let page = Color(UIColor { $0.userInterfaceStyle == .dark ? .darkPage : .lightPage })
}
