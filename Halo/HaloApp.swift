import SwiftUI

@main
struct HaloApp: App {
    @State private var day = Day()
    @State private var stage = Stage()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(day)
                .environment(stage)
        }
    }
}

struct RootView: View {
    @Environment(Stage.self) private var stage

    var body: some View {
        @Bindable var stage = stage
        TabView(selection: $stage.page) {
            Tab("Today", systemImage: "sun.max.fill", value: .today) { TodayView() }
            Tab("Week", systemImage: "calendar", value: .week) { WeekView() }
            Tab("Cities", systemImage: "globe.europe.africa.fill", value: .cities) { CitiesView() }
        }
        // Set on the window: preferredColorScheme leaves the tab bar dark after going back to a light page.
        .onChange(of: stage.page == .cities && stage.nightOutside) { _, night in
            for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                for window in scene.windows { window.overrideUserInterfaceStyle = night ? .dark : .unspecified }
            }
        }
    }
}
