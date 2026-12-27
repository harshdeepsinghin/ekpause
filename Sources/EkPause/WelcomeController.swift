import AppKit
import SwiftUI

struct WelcomeView: View {
    let restSeconds: Int
    let onTakeBreak: () -> Void
    let onDismiss: () -> Void

    static let panelSize = NSSize(width: 420, height: 310)

    private let mint = Color(red: 0.55, green: 0.91, blue: 0.80)
    private let cream = Color(red: 0.96, green: 0.95, blue: 0.91)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 11) {
                ZStack {
                    Circle()
                        .fill(mint.opacity(0.16))
                        .frame(width: 38, height: 38)
                    Image(systemName: "eye")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(mint)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(AppInfo.displayName) is running")
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                        .foregroundStyle(cream)
                    Text("are EkPause lele bhai (come on, take EkPause bro)")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(cream.opacity(0.55))
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 6) {
                welcomeLine("Every 20 minutes of screen time, a nudge appears 10 seconds before your break.")
                welcomeLine("Then look 20 feet away for 20 seconds — the card counts down for you.")
                welcomeLine("It holds during calls and full-screen video or presentations.")
            }
            .padding(.top, 14)

            Text("No permissions. No account. No network.")
                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                .foregroundStyle(mint)
                .padding(.top, 12)

            Spacer(minLength: 10)

            HStack(spacing: 10) {
                Spacer(minLength: 0)
                Button(action: onDismiss) {
                    Text("Got it")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(cream.opacity(0.82))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button(action: onTakeBreak) {
                    Text("Try a \(restSeconds)s break")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(red: 0.04, green: 0.12, blue: 0.12))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(mint))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(22)
        .frame(width: Self.panelSize.width, height: Self.panelSize.height, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.075, green: 0.155, blue: 0.17),
                            Color(red: 0.035, green: 0.075, blue: 0.09),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.09), lineWidth: 1)
        )
    }

    private func welcomeLine(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle()
                .fill(mint.opacity(0.8))
                .frame(width: 5, height: 5)
                .offset(y: -1)
            Text(text)
                .font(.system(size: 12.5, weight: .regular, design: .rounded))
                .foregroundStyle(cream.opacity(0.78))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

final class WelcomeController {
    private var panel: FloatingPanel?

    var isVisible: Bool { panel != nil }

    func show(
        restSeconds: Int,
        onTakeBreak: @escaping () -> Void,
        onDismiss: @escaping () -> Void
    ) {
        hide()
        guard let screen = PanelSupport.activeScreen() else { return }
        let size = WelcomeView.panelSize
        let panel = FloatingPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.animationBehavior = .utilityWindow
        panel.sharingType = .none
        // Set last: NSPanel.isFloatingPanel resets the window level to .floating.
        panel.level = .screenSaver

        let hosting = FirstMouseHostingView(
            rootView: WelcomeView(
                restSeconds: restSeconds,
                onTakeBreak: onTakeBreak,
                onDismiss: onDismiss
            )
            .environment(\.colorScheme, .dark)
        )
        hosting.frame = NSRect(origin: .zero, size: size)
        panel.contentView = hosting
        PanelSupport.placeTopRight(panel, width: size.width, height: size.height, on: screen)
        self.panel = panel
        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
        panel = nil
    }
}
