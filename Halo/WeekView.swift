import SwiftUI

struct WeekDay: Identifiable, Hashable {
    let id: Int
    let name: String
    let sky: String
    let line: String
    let high: Int
    let low: Int
    let chance: Int
    let wind: Int
    let weather: Weather

    static func == (a: WeekDay, b: WeekDay) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    static let all: [WeekDay] = [
        .init(id: 0, name: "Today", sky: "Sun, then rain", line: "Rain from two to five", high: 24, low: 16, chance: 95, wind: 26,
              weather: Weather(day: 0.3, cloud: 0.05, seed: 0)),
        .init(id: 1, name: "Friday", sky: "Showers", line: "Take the umbrella", high: 20, low: 15, chance: 80, wind: 22,
              weather: Weather(day: 0.5, cloud: 0.8, rain: 1, seed: 2)),
        .init(id: 2, name: "Saturday", sky: "Thunderstorms", line: "Stay in, watch the show", high: 19, low: 14, chance: 95, wind: 41,
              weather: Weather(day: 0.5, cloud: 0.66, storm: 1, seed: 5)),
        .init(id: 3, name: "Sunday", sky: "Fog", line: "A slow, milky morning", high: 18, low: 13, chance: 10, wind: 4,
              weather: Weather(day: 0.35, cloud: 0.3, fog: 1, seed: 3)),
        .init(id: 4, name: "Monday", sky: "Cloudy", line: "Bright, with big clouds", high: 21, low: 14, chance: 15, wind: 14,
              weather: Weather(day: 0.62, cloud: 0.42, seed: 7)),
        .init(id: 5, name: "Tuesday", sky: "Sunny", line: "Not a cloud worth naming", high: 25, low: 15, chance: 0, wind: 8,
              weather: Weather(day: 0.45, cloud: 0, seed: 9)),
        .init(id: 6, name: "Wednesday", sky: "Warm and golden", line: "Stay out for the sunset", high: 27, low: 17, chance: 0, wind: 6,
              weather: Weather(day: 0.95, cloud: 0.1, seed: 4)),
    ]
}

/// Seven days, each with its own small orb. Tap one and it grows into the page.
struct WeekView: View {
    @Environment(Stage.self) private var stage
    @Namespace private var glass
    @ScaledMetric(relativeTo: .title) private var highSize = 36.0

    var body: some View {
        @Bindable var stage = stage
        NavigationStack(path: $stage.openDay) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(WeekDay.all) { day in
                        NavigationLink(value: day) { row(day) }
                            .buttonStyle(Sink())
                    }
                }
                .padding(.horizontal, 10)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.page)
            .navigationTitle("Week")
            .navigationSubtitle("Lisbon")
            .toolbarTitleDisplayMode(.inlineLarge)
            .navigationDestination(for: WeekDay.self) { day in
                DayView(day: day).navigationTransition(.zoom(sourceID: day.id, in: glass))
            }
        }
    }

    private func row(_ day: WeekDay) -> some View {
        HStack(spacing: 8) {
            OrbView(weather: day.weather, canTilt: false)
                .frame(width: 88, height: 84)
                .matchedTransitionSource(id: day.id, in: glass)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(day.name).font(.title3.weight(.semibold)).foregroundStyle(Color.primary)
                Text(day.sky).font(.subheadline).foregroundStyle(Color.secondary)
            }
            Spacer(minLength: 8)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(day.low)°").font(.title3).foregroundStyle(Color.secondary)
                Text("\(day.high)°").font(.system(size: min(highSize, 52), weight: .light)).foregroundStyle(Color.primary)
            }
            .monospacedDigit()
        }
        .padding(.trailing, 12)
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(day.name). \(day.sky). High \(day.high), low \(day.low) degrees")
    }
}

/// One day, with its orb full size.
struct DayView: View {
    let day: WeekDay

    var body: some View {
        VStack(spacing: 0) {
            OrbView(weather: day.weather)
                .frame(minHeight: 200)
                .layoutPriority(1)
                .accessibilityLabel(day.sky)
            Reading(degrees: day.high, line: day.line)
            HStack {
                fact("Low", "\(day.low)°")
                fact("Rain", "\(day.chance)%")
                fact("Wind", "\(day.wind) km/h")
            }
            .padding(.horizontal, 24)
            .padding(.top, 26)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
        .background(Color.page)
        .navigationTitle(day.name)
        .navigationSubtitle(day.sky)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func fact(_ name: String, _ value: String) -> some View {
        VStack(spacing: 3) {
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
            Text(name).font(.footnote).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Answers the finger the moment it lands.
struct Sink: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}
