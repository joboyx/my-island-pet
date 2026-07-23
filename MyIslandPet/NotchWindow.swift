import AppKit
import SwiftUI

/// Handles mouse tracking for hover-to-expand behavior.
class NotchTrackingView: NSView {
    var onMouseEntered: (() -> Void)?
    var onMouseExited: (() -> Void)?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach { removeTrackingArea($0) }
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseEntered(with event: NSEvent) { onMouseEntered?() }
    override func mouseExited(with event: NSEvent) { onMouseExited?() }
}

/// Notch-hugging window: collapsed wings + expanded Snorlax tray.
class NotchWindow: NSObject {
    private var panel: NotchPanel!
    private(set) var isExpanded = false
    var viewModel: NotchViewModel!
    private let pet: SnorlaxPet

    private(set) var notchWidth: CGFloat = 185
    private(set) var notchHeight: CGFloat = 32
    private let shadowPadding: CGFloat = 20

    var expandedWidth: CGFloat = 520
    var expandedHeight: CGFloat = 300
    var wingExtension: CGFloat = 200

    init(pet: SnorlaxPet) {
        self.pet = pet
        super.init()

        guard let screen = NSScreen.main else { return }
        detectNotch(screen: screen)

        let closedWidth = notchWidth + wingExtension
        let screenFrame = screen.frame
        let initialFrame = NSRect(
            x: screenFrame.midX - closedWidth / 2,
            y: screenFrame.maxY - notchHeight,
            width: closedWidth,
            height: notchHeight
        )

        panel = NotchPanel(
            contentRect: initialFrame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        let trackingView = NotchTrackingView(frame: NSRect(origin: .zero, size: initialFrame.size))
        trackingView.autoresizingMask = [.width, .height]
        trackingView.onMouseEntered = { [weak self] in self?.expand() }
        trackingView.onMouseExited = { [weak self] in self?.scheduleCollapse() }

        viewModel = NotchViewModel(
            notchWidth: notchWidth,
            notchHeight: notchHeight,
            shadowPadding: shadowPadding
        )

        let contentView = NotchContentView(viewModel: viewModel, pet: pet)
        let hostingView = NSHostingView(rootView: contentView)
        hostingView.frame = trackingView.bounds
        hostingView.autoresizingMask = [.width, .height]

        trackingView.addSubview(hostingView)
        panel.contentView = trackingView
        pet.onGameEnded = { [weak self] in
            self?.scheduleCollapse()
        }
        panel.orderFrontRegardless()
    }

    private func detectNotch(screen: NSScreen) {
        if let topLeft = screen.auxiliaryTopLeftArea,
           let topRight = screen.auxiliaryTopRightArea {
            notchWidth = screen.frame.width - topLeft.width - topRight.width + 4
        }
        if screen.safeAreaInsets.top > 0 {
            notchHeight = screen.safeAreaInsets.top
        } else {
            notchHeight = 32
        }
    }

    private func scheduleCollapse() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
            guard let self else { return }
            let padded = self.panel.frame.insetBy(dx: -15, dy: -15)
            if !padded.contains(NSEvent.mouseLocation) { self.collapse() }
        }
    }

    func expand() {
        guard !isExpanded else { return }
        isExpanded = true
        let screen = NSScreen.main!
        let sf = screen.frame
        let w = expandedWidth + shadowPadding * 2
        let h = expandedHeight + shadowPadding
        let newFrame = NSRect(x: sf.midX - w / 2, y: sf.maxY - h, width: w, height: h)
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.4
            ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            panel.animator().setFrame(newFrame, display: true)
        }
        DispatchQueue.main.async { self.viewModel.isExpanded = true }
    }

    func collapse() {
        guard isExpanded else { return }
        // Keep open while playing so snacks stay catchable
        if pet.isPlaying { return }
        isExpanded = false
        DispatchQueue.main.async { self.viewModel.isExpanded = false }
        let screen = NSScreen.main!
        let sf = screen.frame
        let closedW = notchWidth + wingExtension
        let newFrame = NSRect(
            x: sf.midX - closedW / 2,
            y: sf.maxY - notchHeight,
            width: closedW,
            height: notchHeight
        )
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.35
            ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            panel.animator().setFrame(newFrame, display: true)
        }
    }

    func hide() { panel.orderOut(nil) }
    func show() { panel.orderFrontRegardless() }
    var isVisible: Bool { panel.isVisible }

    func destroy() {
        panel.orderOut(nil)
        panel.contentView = nil
        panel.close()
    }
}

class NotchViewModel: ObservableObject {
    @Published var isExpanded: Bool = false
    let notchWidth: CGFloat
    let notchHeight: CGFloat
    let shadowPadding: CGFloat

    init(notchWidth: CGFloat = 185, notchHeight: CGFloat = 32, shadowPadding: CGFloat = 20) {
        self.notchWidth = notchWidth
        self.notchHeight = notchHeight
        self.shadowPadding = shadowPadding
    }
}
