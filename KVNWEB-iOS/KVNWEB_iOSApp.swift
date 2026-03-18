import SwiftUI

@main
struct KVNWEB_iOSApp: App {
    init() {
        if ProcessInfo.processInfo.arguments.contains("-uitest-reset-state"),
           let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
            UserDefaults.standard.synchronize()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
