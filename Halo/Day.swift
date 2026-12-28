import SwiftUI

/// One made-up autumn day in Lisbon: a bright morning, rain after lunch, a clear evening.
@Observable
final class Day {
    struct Hour: Identifiable {
        let clock: Int
        let degrees: Int
        let feels: Int
        let cloud: Double
        let rain: Double
        let chance: Int
        let wind: Int
        let uv: Int
        let symbol: String
        let sky: String
        let line: String
        var id: Int { clock }

        var time: String {
            let date = Calendar.current.date(bySettingHour: clock, minute: 0, second: 0, of: .now) ?? .now
            return date.formatted(.dateTime.hour())
        }
    }

    static let hours: [Hour] = [
        .init(clock: 7, degrees: 16, feels: 15, cloud: 0.10, rain: 0, chance: 0, wind: 6, uv: 0, symbol: "sun.horizon.fill", sky: "Sunrise", line: "A clear start"),
        .init(clock: 8, degrees: 17, feels: 16, cloud: 0.08, rain: 0, chance: 0, wind: 7, uv: 1, symbol: "sun.max.fill", sky: "Sunny", line: "Sunny until one"),
        .init(clock: 9, degrees: 19, feels: 19, cloud: 0.05, rain: 0, chance: 0, wind: 8, uv: 3, symbol: "sun.max.fill", sky: "Sunny", line: "Sunny until one"),
        .init(clock: 10, degrees: 21, feels: 22, cloud: 0.05, rain: 0, chance: 0, wind: 9, uv: 4, symbol: "sun.max.fill", sky: "Sunny", line: "Sunny until one"),
        .init(clock: 11, degrees: 23, feels: 24, cloud: 0.08, rain: 0, chance: 5, wind: 11, uv: 6, symbol: "sun.max.fill", sky: "Sunny", line: "Sunny until one"),
        .init(clock: 12, degrees: 24, feels: 25, cloud: 0.18, rain: 0, chance: 10, wind: 13, uv: 6, symbol: "sun.max.fill", sky: "Sunny", line: "Sunny until one"),
        .init(clock: 13, degrees: 23, feels: 23, cloud: 0.55, rain: 0.15, chance: 40, wind: 18, uv: 4, symbol: "cloud.sun.fill", sky: "Clouding over", line: "Rain in an hour"),
        .init(clock: 14, degrees: 20, feels: 18, cloud: 0.85, rain: 0.9, chance: 90, wind: 24, uv: 1, symbol: "cloud.rain.fill", sky: "Rain", line: "Rain until five"),
        .init(clock: 15, degrees: 19, feels: 17, cloud: 0.90, rain: 1, chance: 95, wind: 26, uv: 1, symbol: "cloud.heavyrain.fill", sky: "Heavy rain", line: "Rain until five"),
        .init(clock: 16, degrees: 19, feels: 17, cloud: 0.80, rain: 0.9, chance: 80, wind: 22, uv: 1, symbol: "cloud.rain.fill", sky: "Rain", line: "Rain until five"),
        .init(clock: 17, degrees: 20, feels: 19, cloud: 0.45, rain: 0.1, chance: 20, wind: 15, uv: 1, symbol: "cloud.sun.fill", sky: "Clearing", line: "Clearing up"),
        .init(clock: 18, degrees: 19, feels: 19, cloud: 0.20, rain: 0, chance: 5, wind: 10, uv: 0, symbol: "sun.max.fill", sky: "Sunny", line: "A golden evening"),
        .init(clock: 19, degrees: 18, feels: 17, cloud: 0.12, rain: 0, chance: 0, wind: 8, uv: 0, symbol: "sun.horizon.fill", sky: "Sunset", line: "Sunset at 7:20"),
    ]

    static let now = 3
    static let date = Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 1)) ?? .now

    /// Where the strip is right now, between hours too. Only the orb reads this.
    private(set) var place = Double(Day.now)
    /// The hour nearest the middle. Everything written on the page reads this.
    private(set) var index = Day.now

    var hour: Hour { Day.hours[index] }

    func move(to place: Double) {
        let last = Double(Day.hours.count - 1)
        self.place = min(max(place, 0), last)
        let nearest = Int(self.place.rounded())
        if nearest != index { index = nearest }
    }

    var weather: Weather {
        Weather(day: Float(place / Double(Day.hours.count - 1)), cloud: Float(blend(\.cloud)), rain: Float(blend(\.rain)))
    }

    private func blend(_ value: KeyPath<Hour, Double>) -> Double {
        let low = Int(place), high = min(low + 1, Day.hours.count - 1)
        let t = place - Double(low)
        let eased = t * t * (3 - 2 * t)
        return Day.hours[low][keyPath: value] * (1 - eased) + Day.hours[high][keyPath: value] * eased
    }
}
