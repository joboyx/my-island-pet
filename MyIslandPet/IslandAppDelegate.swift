import AppKit
import SwiftUI

/// Menu bar + notch window lifecycle for My Island Pet.
final class IslandAppDelegate: NSObject, NSApplicationDelegate {
    var notchWindow: NotchWindow?
    var statusItem: NSStatusItem?
    let pet = SnorlaxPet()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupMenuBar()
        notchWindow = NotchWindow(pet: pet)
    }

    func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem?.button else { return }
        button.image = NSImage(systemSymbolName: "moon.zzz.fill", accessibilityDescription: "My Island Pet")
        button.image?.size = NSSize(width: 14, height: 14)
        button.image?.isTemplate = true

        let menu = NSMenu()
        let title = NSMenuItem(title: "My Island Pet · Snorlax", action: nil, keyEquivalent: "")
        title.isEnabled = false
        menu.addItem(title)
        menu.addItem(NSMenuItem.separator())

        let show = NSMenuItem(title: "Show Pet", action: #selector(showIsland), keyEquivalent: "s")
        show.target = self
        menu.addItem(show)

        let hide = NSMenuItem(title: "Hide Pet", action: #selector(hideIsland), keyEquivalent: "h")
        hide.target = self
        menu.addItem(hide)

        menu.addItem(NSMenuItem.separator())
        let quit = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem?.menu = menu
    }

    @objc func showIsland() { notchWindow?.show() }
    @objc func hideIsland() { notchWindow?.hide() }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        notchWindow?.destroy()
        notchWindow = nil
        if let item = statusItem {
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }
    }
}
