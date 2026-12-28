import SwiftUI

/// The day as a strip you slide. The hour under the glass is the hour in the orb.
struct HourStrip: View {
    @Environment(Day.self) private var day
    @State private var position = ScrollPosition(idType: Int.self)
    /// False until the strip has reached its first hour, so layout can't move the day.
    @State private var settled = false
    @ScaledMetric(relativeTo: .footnote) private var step = 62.0
    @ScaledMetric(relativeTo: .footnote) private var height = 96.0

    var body: some View {
        GeometryReader { space in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(Array(Day.hours.enumerated()), id: \.offset) { index, hour in
                        Button {
                            withAnimation(.smooth(duration: 0.5)) { position.scrollTo(x: Double(index) * step) }
                        } label: {
                            cell(hour, index: index)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(index == Day.now ? "Now" : hour.time), \(hour.sky), \(hour.degrees) degrees")
                        .accessibilityAddTraits(index == day.index ? .isSelected : [])
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, max(0, (space.size.width - step) / 2), for: .scrollContent)
            .scrollPosition($position)
            .onScrollGeometryChange(for: Double.self) { $0.contentOffset.x + $0.contentInsets.leading } action: { _, x in
                if settled {
                    day.move(to: x / step)
                } else if abs(x - Double(day.index) * step) < 1 {
                    settled = true
                }
            }
            .mask {
                LinearGradient(stops: [
                    .init(color: .clear, location: 0), .init(color: .black, location: 0.16),
                    .init(color: .black, location: 0.84), .init(color: .clear, location: 1),
                ], startPoint: .leading, endPoint: .trailing)
            }
            .background {
                Color.clear
                    .frame(width: step + 6, height: height)
                    .glassEffect(.regular, in: .rect(cornerRadius: 26))
            }
            .onAppear { position.scrollTo(x: Double(day.index) * step) }
        }
        .frame(height: height)
        .sensoryFeedback(.selection, trigger: day.index)
    }

    private func cell(_ hour: Day.Hour, index: Int) -> some View {
        let chosen = index == day.index
        return VStack(spacing: 7) {
            Text(index == Day.now ? "Now" : hour.time)
                .font(.caption.weight(chosen ? .semibold : .medium))
                .foregroundStyle(chosen ? .primary : .secondary)
            symbol(hour)
                .font(.title3)
                .frame(height: 24)
            Text("\(hour.degrees)°")
                .font(.callout.weight(chosen ? .semibold : .regular))
                .monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(width: step, height: height)
        .contentShape(.rect)
    }

    /// System multicolour clouds are white, which vanishes on a light page.
    @ViewBuilder private func symbol(_ hour: Day.Hour) -> some View {
        let image = Image(systemName: hour.symbol)
        if hour.symbol.hasPrefix("cloud") {
            image.symbolRenderingMode(.palette)
                .foregroundStyle(Color(.systemGray2), hour.symbol.contains("sun") ? Color.yellow : .blue)
        } else {
            image.symbolRenderingMode(.multicolor)
        }
    }
}
