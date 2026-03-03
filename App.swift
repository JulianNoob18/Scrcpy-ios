import SwiftUI

@main
struct ScrcpyApp: App {
    @StateObject private var manager = StreamingManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
        }
    }
}