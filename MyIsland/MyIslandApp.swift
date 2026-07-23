import SwiftUI

@main
struct MyIslandApp: App {
    @NSApplicationDelegateAdaptor(IslandAppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}
