import AppKit
import EkPauseCore
import SwiftUI

final class BreakOverlayController {
    private var panel: FloatingPanel?
    private var dimPanel: DimPanel?
    private var model: OverlayModel?
    private var keyMonitor: Any?
    private var screenObserver: NSObjectProtocol?
    private var hideWorkItem: DispatchWorkItem?
    private var isResting = false
    private var isStrict = false
    private var shownAt = Date.distantPast
    private var priorApp: NSRunningApplication?
    private var activatedForTakeover = false

    private(set) var isVisible = false

    var onSkip: (() -> Void)?
    var onSnooze: (() -> Void)?

    private static let longTips: [String] = [
        "Stand up, stretch, and let your eyes focus far away.",
        "Walk to a window and give your body a minute to reset.",
        "Roll your shoulders, blink slowly, and breathe out.",
    ]

    private static let tips: [String] = [
        "Find something far away and let your focus soften.",
        "Blink slowly and take an easy breath.",
        "Let your jaw and shoulders drop.",
        "Look out a window if you have one nearby.",
    ]

    func show(
        restDuration: TimeInterval,
        isStrict: Bool,
        snoozeAvailable: Bool,
        snoozeLabel: String,
        isLongBreak: Bool = false,
        cardSize requestedSize: BreakCardSize = .standard,
        onSkip: @escaping () -> Void,
        onSnooze: @escaping () -> Void
    ) {
        closePanel()
        self.isStrict = isStrict
        self.isResting = true
        self.onSkip = onSkip
        self.onSnooze = onSnooze

        // Full-screen modes need a screen to cover; fall back to the standard card if the
        // display list is momentarily empty.
        let screen = PanelSupport.activeScreen()
        let cardSize = requestedSize.isFullScreen && screen == nil ? BreakCardSize.standard : requestedSize

        let total = max(1, restDuration)
        let tip: String
        if isLongBreak {
            tip = Self.longTips.randomElement() ?? Self.longTips[0]
        } else {
            tip = Self.tips.randomElement() ?? Self.tips[0]
        }
        let model = OverlayModel(
            total: total,
            startedAt: Date(),
            isStrict: isStrict,
            snoozeAvailable: snoozeAvailable,
            snoozeLabel: snoozeLabel,
            tip: tip,
            isLongBreak: isLongBreak,
            onSkip: { [weak self] in self?.onSkip?() },
            onSnooze: { [weak self] in self?.onSnooze?() },
            cardSize: cardSize
        )
        self.model = model

        guard let screen else { return }

        // Takeover intentionally brings EkPause forward and holds input; remember the app that
        // had focus so it can be restored when the break ends.
        if cardSize == .fullScreenTakeover {
            if let front = NSWorkspace.shared.frontmostApplication,
               front.processIdentifier != ProcessInfo.processInfo.processIdentifier {
                priorApp = front
            }
        }

        if cardSize == .fullScreenDim {
            let dim = makeDimPanel(on: screen)
            self.dimPanel = dim
            dim.orderFrontRegardless()
        }

        let isTakeover = cardSize == .fullScreenTakeover
        let layout = OverlayLayout.forSize(cardSize, containerSize: screen.frame.size)
        let size = NSSize(width: layout.panelSize.width, height: layout.panelSize.height)
        let origin = Self.cardOrigin(for: cardSize, size: size, on: screen)
        let style: NSWindow.StyleMask = isTakeover ? [.borderless] : [.borderless, .nonactivatingPanel]
        let panel: FloatingPanel = isTakeover
            ? TakeoverPanel(
                contentRect: NSRect(origin: origin, size: size),
                styleMask: style,
                backing: .buffered,
                defer: false
            )
            : FloatingPanel(
                contentRect: NSRect(origin: origin, size: size),
                styleMask: style,
                backing: .buffered,
                defer: false
            )
        panel.level = .screenSaver
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = !isTakeover
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = !cardSize.isFullScreen
        panel.animationBehavior = .none
        // Best-effort exclusion from captures. Recent ScreenCaptureKit-based capture can ignore
        // this, so call/screen-share suppression remains the primary safeguard.
        panel.sharingType = .none

        let hosting = FirstMouseHostingView(
            rootView: BreakOverlayView(model: model).environment(\.colorScheme, .dark)
        )
        hosting.frame = NSRect(origin: .zero, size: size)
        hosting.autoresizingMask = [.width, .height]
        panel.contentView = hosting
        self.panel = panel
        isVisible = true
        shownAt = Date()

        if isTakeover {
            // Opt-in takeover: activate, make the full-screen panel key, and hold keys/clicks
            // on this display until the break ends (Cmd+Tab still switches apps).
            NSApp.activate(ignoringOtherApps: true)
            activatedForTakeover = true
            panel.makeKeyAndOrderFront(nil)
            panel.orderFrontRegardless()
        } else {
            // Deliberately do NOT activate the app or make the panel key: typing keeps going to
            // whatever the user was doing. Buttons use acceptsFirstMouse, so clicks work directly.
            panel.orderFrontRegardless()
        }
        installKeyMonitor()
        installScreenObserver()
    }

    /// Briefly show a compliment after a completed rest, then close automatically.
    func showCompleted() {
        guard isVisible, isResting else { return }
        isResting = false
        removeKeyMonitor()
        withAnimation(.easeOut(duration: 0.2)) {
            model?.mode = .completed
        }
        let work = DispatchWorkItem { [weak self] in
            self?.hide()
        }
        hideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: work)
    }

    func updateStrict(_ strict: Bool) {
        isStrict = strict
        model?.isStrict = strict
    }

    func hide() {
        closePanel()
    }

    // MARK: - Private

    private func makeDimPanel(on screen: NSScreen) -> DimPanel {
        let dim = DimPanel(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        dim.level = .screenSaver
        dim.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        dim.isOpaque = false
        dim.backgroundColor = .clear
        dim.hasShadow = false
        dim.ignoresMouseEvents = true
        dim.hidesOnDeactivate = false
        dim.isReleasedWhenClosed = false
        dim.isMovableByWindowBackground = false
        dim.animationBehavior = .none
        dim.sharingType = .none

        let hosting = NSHostingView(
            rootView: DimBackdropView().environment(\.colorScheme, .dark)
        )
        hosting.frame = NSRect(origin: .zero, size: screen.frame.size)
        hosting.autoresizingMask = [.width, .height]
        dim.contentView = hosting
        return dim
    }

    private static func cardOrigin(for cardSize: BreakCardSize, size: NSSize, on screen: NSScreen) -> NSPoint {
        switch cardSize {
        case .fullScreenDim:
            return NSPoint(
                x: screen.frame.midX - size.width / 2,
                y: screen.frame.midY - size.height / 2
            )
        case .fullScreenTakeover:
            return screen.frame.origin
        default:
            return NSPoint(
                x: screen.frame.midX - size.width / 2,
                y: screen.frame.midY - size.height / 2 + 24
            )
        }
    }

    private func installScreenObserver() {
        removeScreenObserver()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.screensDidChange()
        }
    }

    private func removeScreenObserver() {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
            self.screenObserver = nil
        }
    }

    private func screensDidChange() {
        guard isVisible else { return }
        guard let screen = PanelSupport.activeScreen() else {
            closePanel()
            return
        }
        dimPanel?.setFrame(screen.frame, display: true)
        guard let panel, let model else { return }
        let layout = OverlayLayout.forSize(model.cardSize, containerSize: screen.frame.size)
        let size = NSSize(width: layout.panelSize.width, height: layout.panelSize.height)
        let origin = Self.cardOrigin(for: model.cardSize, size: size, on: screen)
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
    }

    private func closePanel() {
        hideWorkItem?.cancel()
        hideWorkItem = nil
        removeKeyMonitor()
        removeScreenObserver()
        // Capture focus state before ordering out panels: closing the last window can make an
        // accessory app inactive, which would otherwise skip focus restoration.
        let restoreFocus = activatedForTakeover && NSApp.isActive
        activatedForTakeover = false
        let prior = priorApp
        priorApp = nil
        dimPanel?.orderOut(nil)
        dimPanel = nil
        panel?.orderOut(nil)
        panel = nil
        model = nil
        isVisible = false
        isResting = false
        if restoreFocus, let prior, !prior.isTerminated {
            prior.activate(options: [])
            // An activation requested from inside key-event handling (e.g. Esc skip) can be
            // dropped by AppKit; retry once on the next run-loop turn if focus didn't move.
            DispatchQueue.main.async { [weak self] in
                guard self?.panel == nil else { return }
                if NSWorkspace.shared.frontmostApplication?.processIdentifier
                    != prior.processIdentifier {
                    prior.activate(options: [])
                }
            }
        }
    }

    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, let panel = self.panel, event.keyCode == 53 else { return event }
            // Only consume Esc when this card has keyboard focus (the user clicked it), and
            // ignore it for the first 1.5 s so a reflexive Esc can't instantly skip a break.
            // A non-activating panel becomes key without NSApp becoming active, so don't test that.
            guard panel.isKeyWindow else { return event }
            if Date().timeIntervalSince(self.shownAt) < 1.5 { return nil }
            if self.isStrict || !self.isResting { return nil }
            // Run the skip on the next run-loop turn so takeover focus restoration happens
            // outside key-event dispatch (activation requests can be dropped from there).
            let skip = self.onSkip
            DispatchQueue.main.async { skip?() }
            return nil
        }
    }

    private func removeKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }
}
