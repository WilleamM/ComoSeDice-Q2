import SwiftUI

@main
struct ComoSeDiceApp: App {

    // shared across all tabs
    @StateObject var viewModel = TranslateViewModel()
    @StateObject var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView()
                    .tabItem {
                        Label("Home", systemImage: "house")
                    }

                TranslateView()
                    .tabItem {
                        Label("Translate", systemImage: "text.bubble")
                    }

                ResultsView()
                    .tabItem {
                        Label("History", systemImage: "clock")
                    }

                PracticeView()
                    .tabItem {
                        Label("Practice", systemImage: "message")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape")
                    }
            }
            .environmentObject(viewModel)
            .environmentObject(settings)
        }
    }
}
