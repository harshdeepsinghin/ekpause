import CoreGraphics
import Testing
@testable import EkPauseCore

@Suite struct OverlayLayoutTests {
    @Test func standardMatchesOriginal440x320Card() {
        let layout = OverlayLayout.forSize(.standard)
        #expect(layout.panelSize == CGSize(width: 440, height: 320))
        #expect(layout.ringSize == 122)
        #expect(layout.ringLineWidth == 7)
        #expect(layout.ringFontSize == 46)
        #expect(layout.ringUnitFontSize == 17)
        #expect(layout.titleFontSize == 26)
        #expect(layout.subtitleFontSize == 13.5)
        #expect(layout.subtitleWidth == 340)
        #expect(layout.subtitleHeight == 38)
        #expect(layout.controlFontSize == 13)
        #expect(layout.topPadding == 26)
        #expect(layout.bottomPadding == 22)
        #expect(layout.ringCornerRadius == 28)
        #expect(layout.longTitleFontSize == 24)
        #expect(layout.glowDiameter == 340)
        #expect(layout.glowBlur == 26)
    }

    @Test func compactLargeAndDimHaveExpectedCardSizes() {
        let compact = OverlayLayout.forSize(.compact)
        #expect(compact.panelSize == CGSize(width: 380, height: 276))
        #expect(compact.ringSize == 104)

        let large = OverlayLayout.forSize(.large)
        #expect(large.panelSize == CGSize(width: 560, height: 408))
        #expect(large.ringSize == 160)

        let dim = OverlayLayout.forSize(.fullScreenDim)
        #expect(dim.panelSize == CGSize(width: 640, height: 460))
        #expect(dim.ringSize == 160)
        #expect(dim.titleFontSize == 34)
        #expect(dim.subtitleFontSize == 15.5)
        #expect(dim.controlFontSize == 14)
    }

    @Test func takeoverFillsContainerAndScalesResponsively() {
        let hd = OverlayLayout.forSize(.fullScreenTakeover, containerSize: CGSize(width: 1280, height: 800))
        #expect(hd.panelSize == CGSize(width: 1280, height: 800))
        #expect(hd.ringSize == 240)
        #expect(hd.ringFontSize == 91)
        #expect(hd.titleFontSize == 44)
        #expect(hd.subtitleFontSize == 17)
        #expect(hd.controlFontSize == 15)
        #expect(hd.subtitleWidth == 760)
        #expect(hd.subtitleHeight == 49)

        // Default container when no display size is supplied.
        let fallback = OverlayLayout.forSize(.fullScreenTakeover)
        #expect(fallback == hd)

        let short = OverlayLayout.forSize(.fullScreenTakeover, containerSize: CGSize(width: 1280, height: 720))
        #expect(short.panelSize == CGSize(width: 1280, height: 720))
        #expect(short.ringSize == 216)
        #expect(short.titleFontSize == 40)
        #expect(abs(short.subtitleFontSize - 15.3) < 0.001)
        #expect(short.controlFontSize == 14)
        #expect(short.ringLineWidth == 12)

        // Smallest clamp keeps type readable and content within the screen width.
        let tiny = OverlayLayout.forSize(.fullScreenTakeover, containerSize: CGSize(width: 800, height: 480))
        #expect(tiny.panelSize == CGSize(width: 800, height: 480))
        #expect(tiny.ringSize == 144)
        #expect(tiny.titleFontSize == 26)
        #expect(tiny.subtitleFontSize == 12)
        #expect(tiny.controlFontSize == 12)
        #expect(tiny.subtitleWidth == 640)
        #expect(tiny.subtitleHeight == 35)
    }
}
