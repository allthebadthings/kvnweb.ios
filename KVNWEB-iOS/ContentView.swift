import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack { LandingView() }
                .tabItem { Label("Home", systemImage: "house") }

            NavigationStack { ChatListView() }
                .tabItem { Label("Chat", systemImage: "message") }

            NavigationStack { WorkbenchView() }
                .tabItem { Label("Workbench", systemImage: "hammer") }

            NavigationStack { SettingsView() }
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .tint(.indigo)
    }
}

#Preview {
    ContentView()
}
