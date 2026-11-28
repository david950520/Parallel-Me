import SwiftUI

@main struct MyApp: App {
    @State private var settings = GameSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(settings)
        }
    }
}
