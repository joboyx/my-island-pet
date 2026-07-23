import SwiftUI

@main
struct MyIslandPetApp: App {
    @NSApplicationDelegateAdaptor(IslandAppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}
