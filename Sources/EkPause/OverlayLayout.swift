import CoreGraphics
import EkPauseCore

/// Per-size metrics for the break card. Standard matches the original 440×320 card
/// exactly; Compact and Large scale the ring, type and spacing independently so text
/// and buttons never clip at any size.
struct OverlayLayout {
    let panelSize: CGSize
    let ringSize: CGFloat
    let ringLineWidth: CGFloat
    let ringFontSize: CGFloat
    let ringUnitFontSize: CGFloat
    let titleFontSize: CGFloat
    let subtitleFontSize: CGFloat
    let subtitleWidth: CGFloat
    let subtitleHeight: CGFloat
    let controlFontSize: CGFloat
    let horizontalPadding: CGFloat
    let topPadding: CGFloat
    let bottomPadding: CGFloat

    static func forSize(_ size: BreakCardSize) -> OverlayLayout {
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
        case .standard, .fullScreenTakeover:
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
    var longTitleFontSize: CGFloat { titleFontSize - 2 }
    var ringCornerRadius: CGFloat { (ringSize * 0.23).rounded() }
    var titleTopPadding: CGFloat { (ringFontSize * 0.35).rounded() }
    var checkmarkFontSize: CGFloat { (ringSize * 40 / 122).rounded() }
    var buttonVerticalPadding: CGFloat { max(5, (controlFontSize * 0.6).rounded()) }
    var snoozeHorizontalPadding: CGFloat { max(10, (controlFontSize * 1.23).rounded()) }
    var skipHorizontalPadding: CGFloat { max(12, (controlFontSize * 1.54).rounded()) }
    var secondaryControlFontSize: CGFloat { controlFontSize - 0.5 }

    // The soft mint glow scales with the ring; standard's values stay 340 / 26 / -75.
    var glowDiameter: CGFloat { 340 * (ringSize / 122) }
    var glowBlur: CGFloat { 26 * (ringSize / 122) }
    var glowOffsetY: CGFloat { -75 * (ringSize / 122) }
}
