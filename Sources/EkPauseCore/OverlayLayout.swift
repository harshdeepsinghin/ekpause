import CoreGraphics

/// Per-size metrics for the break card. Standard matches the original 440×320 card
/// exactly; Compact and Large scale the ring, type and spacing independently so text
/// and buttons never clip at any size.
public struct OverlayLayout: Equatable {
    public let panelSize: CGSize
    public let ringSize: CGFloat
    public let ringLineWidth: CGFloat
    public let ringFontSize: CGFloat
    public let ringUnitFontSize: CGFloat
    public let titleFontSize: CGFloat
    public let subtitleFontSize: CGFloat
    public let subtitleWidth: CGFloat
    public let subtitleHeight: CGFloat
    public let controlFontSize: CGFloat
    public let horizontalPadding: CGFloat
    public let topPadding: CGFloat
    public let bottomPadding: CGFloat

    public static func forSize(_ size: BreakCardSize, containerSize: CGSize? = nil) -> OverlayLayout {
        switch size {
        case .compact:
            return OverlayLayout(
                panelSize: CGSize(width: 380, height: 276),
                ringSize: 104,
                ringLineWidth: 6,
                ringFontSize: 38,
                ringUnitFontSize: 14,
                titleFontSize: 22,
                subtitleFontSize: 12,
                subtitleWidth: 300,
                subtitleHeight: 34,
                controlFontSize: 12,
                horizontalPadding: 0,
                topPadding: 18,
                bottomPadding: 16
            )
        case .fullScreenTakeover:
            let container = containerSize ?? CGSize(width: 1280, height: 800)
            let width = max(1, container.width)
            let height = max(1, container.height)
            // Responsive clamp so short or narrow displays never clip the takeover content.
            let scale = min(1.0, max(0.55, min(height / 800.0, width / 1100.0)))
            let ring = min(260.0, height * 0.30, width * 0.28)
            let ringFont = (ring * 0.38).rounded()
            let titleFont = max(26.0, (44.0 * scale).rounded())
            let subtitleFont = max(12.0, 17.0 * scale)
            let controlFont = max(12.0, (15.0 * scale).rounded())
            return OverlayLayout(
                panelSize: CGSize(width: width, height: height),
                ringSize: ring,
                ringLineWidth: max(6.0, (ring * 0.055).rounded()),
                ringFontSize: ringFont,
                ringUnitFontSize: (ringFont * 0.36).rounded(),
                titleFontSize: titleFont,
                subtitleFontSize: subtitleFont,
                subtitleWidth: min(max(320.0, width - 160.0), 760.0),
                subtitleHeight: (subtitleFont * 2.9).rounded(),
                controlFontSize: controlFont,
                horizontalPadding: 24,
                topPadding: 0,
                bottomPadding: 0
            )
        case .fullScreenDim:
            return OverlayLayout(
                panelSize: CGSize(width: 640, height: 460),
                ringSize: 160,
                ringLineWidth: 8,
                ringFontSize: 60,
                ringUnitFontSize: 22,
                titleFontSize: 34,
                subtitleFontSize: 15.5,
                subtitleWidth: 500,
                subtitleHeight: 44,
                controlFontSize: 14,
                horizontalPadding: 0,
                topPadding: 34,
                bottomPadding: 30
            )
        case .large:
            return OverlayLayout(
                panelSize: CGSize(width: 560, height: 408),
                ringSize: 160,
                ringLineWidth: 8,
                ringFontSize: 60,
                ringUnitFontSize: 22,
                titleFontSize: 32,
                subtitleFontSize: 15.5,
                subtitleWidth: 440,
                subtitleHeight: 46,
                controlFontSize: 15,
                horizontalPadding: 0,
                topPadding: 34,
                bottomPadding: 30
            )
        case .standard:
            return OverlayLayout(
                panelSize: CGSize(width: 440, height: 320),
                ringSize: 122,
                ringLineWidth: 7,
                ringFontSize: 46,
                ringUnitFontSize: 17,
                titleFontSize: 26,
                subtitleFontSize: 13.5,
                subtitleWidth: 340,
                subtitleHeight: 38,
                controlFontSize: 13,
                horizontalPadding: 0,
                topPadding: 26,
                bottomPadding: 22
            )
        }
    }
}

extension OverlayLayout {
    public var longTitleFontSize: CGFloat { titleFontSize - 2 }
    public var ringCornerRadius: CGFloat { (ringSize * 0.23).rounded() }
    public var titleTopPadding: CGFloat { (ringFontSize * 0.35).rounded() }
    public var checkmarkFontSize: CGFloat { (ringSize * 40 / 122).rounded() }
    public var buttonVerticalPadding: CGFloat { max(5, (controlFontSize * 0.6).rounded()) }
    public var snoozeHorizontalPadding: CGFloat { max(10, (controlFontSize * 1.23).rounded()) }
    public var skipHorizontalPadding: CGFloat { max(12, (controlFontSize * 1.54).rounded()) }
    public var secondaryControlFontSize: CGFloat { controlFontSize - 0.5 }

    // The soft mint glow scales with the ring; standard's values stay 340 / 26 / -75.
    public var glowDiameter: CGFloat { 340 * (ringSize / 122) }
    public var glowBlur: CGFloat { 26 * (ringSize / 122) }
    public var glowOffsetY: CGFloat { -75 * (ringSize / 122) }
}
