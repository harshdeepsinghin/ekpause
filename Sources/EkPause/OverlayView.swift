import Combine
import EkPauseCore
import SwiftUI

final class OverlayModel: ObservableObject {
    enum Mode {
        case resting
        case completed
    }

    @Published var mode: Mode = .resting
    @Published var isStrict: Bool
    let total: TimeInterval
    let startedAt: Date
    let snoozeAvailable: Bool
    let snoozeLabel: String
    let tip: String
    let isLongBreak: Bool
    let cardSize: BreakCardSize
    let onSkip: () -> Void
    let onSnooze: () -> Void

    init(
        total: TimeInterval,
        startedAt: Date,
        isStrict: Bool,
        snoozeAvailable: Bool,
        snoozeLabel: String,
        tip: String,
        isLongBreak: Bool = false,
        onSkip: @escaping () -> Void,
        onSnooze: @escaping () -> Void,
        cardSize: BreakCardSize = .standard
    ) {
        self.total = total
        self.startedAt = startedAt
        self.isStrict = isStrict
        self.snoozeAvailable = snoozeAvailable
        self.snoozeLabel = snoozeLabel
        self.tip = tip
        self.isLongBreak = isLongBreak
        self.cardSize = cardSize
        self.onSkip = onSkip
        self.onSnooze = onSnooze
    }
}

struct BreakOverlayView: View {
    @ObservedObject var model: OverlayModel

    private let mint = Color(red: 0.55, green: 0.91, blue: 0.80)
    private let cream = Color(red: 0.96, green: 0.95, blue: 0.91)

    private var increaseContrast: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
    }

    var body: some View {
        TimelineView(.periodic(from: model.startedAt, by: 1.0 / 15.0)) { context in
            if model.cardSize == .fullScreenTakeover {
                GeometryReader { proxy in
                    takeover(now: context.date, size: proxy.size)
                }
            } else {
                card(now: context.date)
            }
        }
    }

    private func remaining(_ now: Date) -> TimeInterval {
        if model.mode == .completed { return 0 }
        return max(0, model.startedAt.addingTimeInterval(model.total).timeIntervalSince(now))
    }

    private func ringProgress(_ now: Date) -> CGFloat {
        if model.mode == .completed { return 1 }
        return CGFloat(max(0, min(1, remaining(now) / model.total)))
    }

    private func secondsLeft(_ now: Date) -> Int {
        Int(ceil(remaining(now)))
    }

    private func ringView(now: Date, layout: OverlayLayout) -> some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(increaseContrast ? 0.28 : 0.09), lineWidth: layout.ringLineWidth)
            Circle()
                .trim(from: 0, to: ringProgress(now))
                .stroke(
                    LinearGradient(
                        colors: [mint, Color(red: 0.45, green: 0.78, blue: 0.95)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: layout.ringLineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.25), value: ringProgress(now))

            if model.mode == .completed {
                Image(systemName: "checkmark")
                    .font(.system(size: layout.checkmarkFontSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(mint)
                    .transition(.scale(scale: 0.7).combined(with: .opacity))
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(secondsLeft(now))")
                        .font(.system(size: layout.ringFontSize, weight: .medium, design: .rounded))
                        .monospacedDigit()
                    Text("s")
                        .font(.system(size: layout.ringUnitFontSize, weight: .medium, design: .rounded))
                        .opacity(0.55)
                }
                .foregroundStyle(cream)
            }
        }
        .frame(width: layout.ringSize, height: layout.ringSize)
    }

    private func card(now: Date) -> some View {
        let layout = OverlayLayout.forSize(model.cardSize)
        return ZStack {
            background(layout: layout)

            VStack(spacing: 0) {
                ringView(now: now, layout: layout)
                    .padding(.top, 2)

                Text(titleText)
                    .font(.system(
                        size: model.isLongBreak ? layout.longTitleFontSize : layout.titleFontSize,
                        weight: .semibold,
                        design: .rounded
                    ))
                    .foregroundStyle(cream)
                    .padding(.top, layout.titleTopPadding)

                Text(subtitleText)
                    .font(.system(size: layout.subtitleFontSize, weight: .regular, design: .rounded))
                    .foregroundStyle(cream.opacity(increaseContrast ? 0.85 : 0.68))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .frame(width: layout.subtitleWidth, height: layout.subtitleHeight, alignment: .top)
                    .padding(.top, 6)

                Spacer(minLength: 0)

                controls(layout: layout)
                    .padding(.bottom, layout.bottomPadding)
            }
            .padding(.top, layout.topPadding)
            .padding(.horizontal, layout.horizontalPadding)
        }
        .frame(width: layout.panelSize.width, height: layout.panelSize.height)
    }

    private func takeover(now: Date, size: CGSize) -> some View {
        let layout = OverlayLayout.forSize(.fullScreenTakeover, containerSize: size)
        return ZStack {
            takeoverBackground(layout: layout)

            VStack(spacing: 0) {
                ringView(now: now, layout: layout)

                Text(titleText)
                    .font(.system(
                        size: model.isLongBreak ? layout.longTitleFontSize : layout.titleFontSize,
                        weight: .semibold,
                        design: .rounded
                    ))
                    .foregroundStyle(cream)
                    .padding(.top, layout.titleTopPadding)

                Text(subtitleText)
                    .font(.system(size: layout.subtitleFontSize, weight: .regular, design: .rounded))
                    .foregroundStyle(cream.opacity(increaseContrast ? 0.85 : 0.68))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .frame(width: layout.subtitleWidth, height: layout.subtitleHeight, alignment: .top)
                    .padding(.top, max(8, (layout.subtitleFontSize * 0.4).rounded()))

                controls(layout: layout)
                    .padding(.top, max(24, (layout.ringFontSize * 0.62).rounded()))
            }
            .padding(.horizontal, layout.horizontalPadding)
        }
        .frame(width: size.width, height: size.height)
    }

    private func takeoverBackground(layout: OverlayLayout) -> some View {
        ZStack {
            LinearGradient(
                colors: increaseContrast
                    ? [
                        Color(red: 0.03, green: 0.075, blue: 0.085),
                        Color(red: 0.008, green: 0.022, blue: 0.03),
                    ]
                    : [
                        Color(red: 0.06, green: 0.14, blue: 0.155),
                        Color(red: 0.022, green: 0.055, blue: 0.07),
                    ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(
                    RadialGradient(
                        colors: [mint.opacity(increaseContrast ? 0.26 : 0.20), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: layout.ringSize * 1.9
                    )
                )
                .frame(width: layout.glowDiameter, height: layout.glowDiameter)
                .blur(radius: layout.glowBlur)
                .offset(y: layout.glowOffsetY)
        }
        .frame(width: layout.panelSize.width, height: layout.panelSize.height)
        .clipped()
    }

    private var titleText: String {
        if model.mode == .completed { return "Eyes rested" }
        return model.isLongBreak ? "Long break — step away" : "Look 20 feet away"
    }

    private var subtitleText: String {
        if model.mode == .completed {
            return model.isLongBreak ? "Break's over — welcome back." : "Nice work — back to it."
        }
        return model.tip
    }

    private func background(layout: OverlayLayout) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: layout.ringCornerRadius, style: .continuous)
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
            Circle()
                .fill(
                    RadialGradient(
                        colors: [mint.opacity(0.20), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 170 * (layout.ringSize / 122)
                    )
                )
                .frame(width: layout.glowDiameter, height: layout.glowDiameter)
                .blur(radius: layout.glowBlur)
                .offset(y: layout.glowOffsetY)
            RoundedRectangle(cornerRadius: layout.ringCornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(increaseContrast ? 0.28 : 0.09), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: layout.ringCornerRadius, style: .continuous))
    }

    @ViewBuilder
    private func controls(layout: OverlayLayout) -> some View {
        if model.mode == .resting {
            if model.isStrict {
                Label("Strict mode — no skipping", systemImage: "lock.fill")
                    .font(.system(size: layout.secondaryControlFontSize, weight: .medium, design: .rounded))
                    .foregroundStyle(cream.opacity(0.62))
            } else {
                HStack(spacing: 10) {
                    if model.snoozeAvailable {
                        Button(action: model.onSnooze) {
                            Text("Snooze \(model.snoozeLabel)")
                                .font(.system(size: layout.controlFontSize, weight: .medium, design: .rounded))
                                .foregroundStyle(cream.opacity(0.9))
                                .padding(.horizontal, layout.snoozeHorizontalPadding)
                                .padding(.vertical, layout.buttonVerticalPadding)
                                .background(Capsule().fill(Color.white.opacity(0.08)))
                                .overlay(
                                    Capsule().strokeBorder(Color.white.opacity(0.09), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text("Snooze used this cycle")
                            .font(.system(size: layout.secondaryControlFontSize, weight: .medium, design: .rounded))
                            .foregroundStyle(cream.opacity(0.58))
                            .padding(.horizontal, 6)
                    }

                    Button(action: model.onSkip) {
                        Text("Skip")
                            .font(.system(size: layout.controlFontSize, weight: .medium, design: .rounded))
                            .foregroundStyle(cream.opacity(0.8))
                            .padding(.horizontal, layout.skipHorizontalPadding)
                            .padding(.vertical, layout.buttonVerticalPadding)
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .help("Skip this break (click the card, then Esc also works)")
                }
            }
        } else {
            Color.clear.frame(height: 34)
        }
    }
}

/// Full-display dim layer drawn behind the centered card in “Full screen — dim” mode.
/// It has no animation transitions, so it is safe with Reduce Motion enabled. With
/// Reduce Transparency it becomes fully opaque; Increase Contrast deepens it.
struct DimBackdropView: View {
    private var reduceTransparency: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
    }

    private var increaseContrast: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
    }

    var body: some View {
        let base = increaseContrast
            ? Color(red: 0.008, green: 0.025, blue: 0.03)
            : Color(red: 0.02, green: 0.06, blue: 0.07)
        base
            .opacity(reduceTransparency ? 1.0 : 0.58)
            .ignoresSafeArea()
    }
}
