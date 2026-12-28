import SwiftUI

struct City: Identifiable {
    let id: Int
    let name: String
    let time: String
    let degrees: Int
    let line: String
    let weather: Weather

    /// Ten in the morning in Lisbon, and what that is elsewhere.
    static let all: [City] = [
        .init(id: 0, name: "Lisbon", time: "10:00 AM", degrees: 21, line: "Sunny until one",
              weather: Weather(day: 0.3, cloud: 0.05, seed: 0)),
        .init(id: 1, name: "Tokyo", time: "6:00 PM", degrees: 19, line: "Clear and moonlit",
              weather: Weather(day: 0.60, cloud: 0.04, night: 1, seed: 6)),
        .init(id: 2, name: "Singapore", time: "5:00 PM", degrees: 29, line: "Thunder until six",
              weather: Weather(day: 0.5, cloud: 0.66, storm: 1, seed: 5)),
        .init(id: 3, name: "Tromsø", time: "11:00 AM", degrees: 0, line: "First snow of the year",
              weather: Weather(day: 0.35, cloud: 0.12, snow: 1, seed: 8)),
    ]
}

/// Swipe between cities. One orb melts into the next, and night falls on the page.
struct CitiesView: View {
    @Environment(Stage.self) private var stage
    /// Which city is on screen, and how far between two.
    @State private var place = 0.0
    @State private var position = ScrollPosition(idType: Int.self)

    private var index: Int { min(max(Int(place.rounded()), 0), City.all.count - 1) }
    /// Words fade while two orbs are joined.
    private var clarity: Double { max(0, 1 - abs(place - Double(index)) * 3.2) }

    private var night: Double {
        let low = min(max(Int(place), 0), City.all.count - 1), high = min(low + 1, City.all.count - 1)
        let t = min(max(place - Double(low), 0), 1), e = t * t * (3 - 2 * t)
        func dark(_ i: Int) -> Double { let w = City.all[i].weather; return Double(max(w.night, w.storm)) }
        return dark(low) * (1 - e) + dark(high) * e
    }

    var body: some View {
        let city = City.all[index]
        // Asked of the screen, not the view, because this page changes its own scheme.
        let systemIsDark = UIScreen.main.traitCollection.userInterfaceStyle == .dark
        let low = min(max(Int(place), 0), City.all.count - 1)

        NavigationStack {
            ZStack {
                Color(systemIsDark ? .darkPage : .lightPage).mix(with: Color(.darkPage), by: night).ignoresSafeArea()
                VStack(spacing: 0) {
                    OrbView(
                        weather: City.all[low].weather,
                        next: low + 1 < City.all.count ? City.all[low + 1].weather : nil,
                        slide: place - Double(low),
                        dark: systemIsDark ? 1 : night,
                        canTilt: false
                    )
                    .frame(minHeight: 200)
                    .layoutPriority(1)
                    .accessibilityHidden(true)
                    VStack(spacing: 14) {
                        Reading(degrees: city.degrees, line: city.line)
                            .opacity(clarity)
                            .blur(radius: (1 - clarity) * 8)
                        Dots(count: City.all.count, index: index) { go(to: $0) }
                    }
                    .padding(.bottom, 22)
                }
                pages
            }
            .navigationTitle(city.name)
            .navigationSubtitle(city.time)
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("Cities", systemImage: "list.bullet") {
                        Picker("City", selection: Binding { index } set: { go(to: $0) }) {
                            ForEach(City.all) { Text($0.name).tag($0.id) }
                        }
                    }
                }
            }
        }
        .onChange(of: night > 0.5, initial: true) { _, dark in stage.nightOutside = dark }
        .sensoryFeedback(.impact(weight: .light), trigger: index)
    }

    /// Clear pages on top take the swipe, with the system's own paging feel.
    private var pages: some View {
        GeometryReader { space in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(City.all) { city in
                        Color.clear
                            .contentShape(.rect)
                            .frame(width: space.size.width)
                            .accessibilityElement()
                            .accessibilityLabel("\(city.name), \(city.time). \(city.degrees) degrees. \(city.line)")
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.paging)
            .scrollPosition($position)
            .onScrollGeometryChange(for: Double.self) { $0.contentOffset.x / max(1, $0.containerSize.width) } action: { _, x in
                place = x
            }
            .onChange(of: wanted) { _, page in
                guard let page else { return }
                withAnimation(.smooth(duration: 0.7)) { position.scrollTo(x: Double(page) * space.size.width) }
                wanted = nil
            }
        }
        // Leaves the page dots free to be tapped.
        .padding(.bottom, 56)
    }

    @State private var wanted: Int?
    private func go(to page: Int) { wanted = page }
}

/// The system's page dots.
private struct Dots: UIViewRepresentable {
    var count: Int
    var index: Int
    var choose: (Int) -> Void

    func makeCoordinator() -> Target { Target() }

    func makeUIView(context: Context) -> UIPageControl {
        let dots = UIPageControl()
        dots.numberOfPages = count
        dots.pageIndicatorTintColor = .tertiaryLabel
        dots.currentPageIndicatorTintColor = .label
        dots.addTarget(context.coordinator, action: #selector(Target.changed), for: .valueChanged)
        return dots
    }

    func updateUIView(_ dots: UIPageControl, context: Context) {
        context.coordinator.choose = choose
        if dots.currentPage != index { dots.currentPage = index }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIPageControl, context: Context) -> CGSize? {
        uiView.intrinsicContentSize
    }

    final class Target: NSObject {
        var choose: (Int) -> Void = { _ in }
        @objc func changed(_ dots: UIPageControl) { choose(dots.currentPage) }
    }
}
