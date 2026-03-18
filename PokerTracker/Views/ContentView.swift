import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            SessionView()
                .tabItem {
                    Label("Session", systemImage: "suit.club.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
    }
}
