import SwiftUI

struct TodayView: View {
    @Environment(Day.self) private var day
    @State private var showsDetails = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TodayOrb()
                    .frame(minHeight: 200)
                    .layoutPriority(1)
                VStack(spacing: 20) {
                    Reading(degrees: day.hour.degrees, line: day.hour.line)
                    HourStrip()
                }
                .padding(.bottom, 10)
                // Otherwise the big number shows through the glass sheet.
                .opacity(showsDetails ? 0 : 1)
                .animation(.smooth(duration: 0.3), value: showsDetails)
            }
            .background(Color.page)
            .navigationTitle("Lisbon")
            .navigationSubtitle(Day.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Details", systemImage: "info") { showsDetails = true }
                }
            }
            .sheet(isPresented: $showsDetails) { DetailsSheet() }
        }
    }
}

struct DetailsSheet: View {
    @Environment(Day.self) private var day
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                row("Feels Like", "thermometer.medium", .orange, "\(day.hour.feels)°")
                row("Chance of Rain", "umbrella.fill", .blue, "\(day.hour.chance)%")
                row("Wind", "wind", .teal, "\(day.hour.wind) km/h")
                row("UV Index", "sun.max.fill", .yellow, "\(day.hour.uv)")
            }
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle(day.index == Day.now ? "Now" : day.hour.time)
            .navigationSubtitle(day.hour.sky)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.height(340), .large])
        // No dimming, so the orb stays lit and can still be turned.
        .presentationBackgroundInteraction(.enabled(upThrough: .height(340)))
    }

    private func row(_ title: String, _ symbol: String, _ color: Color, _ value: String) -> some View {
        LabeledContent {
            Text(value).monospacedDigit().foregroundStyle(.primary)
        } label: {
            Label { Text(title) } icon: { Image(systemName: symbol).foregroundStyle(color) }
        }
    }
}

/// Kept apart, so only the orb is redrawn while the hours slide.
private struct TodayOrb: View {
    @Environment(Day.self) private var day
    var body: some View {
        OrbView(weather: day.weather).accessibilityLabel(day.hour.sky)
    }
}
