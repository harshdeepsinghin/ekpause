import Testing
@testable import EkPauseCore

@Suite struct BreakCardSizeTests {
    @Test func nilAndUnknownValuesFallBackToStandard() {
        #expect(BreakCardSize(storedValue: nil) == .standard)
        #expect(BreakCardSize(storedValue: "giant") == .standard)
        #expect(BreakCardSize(storedValue: "") == .standard)
    }

    @Test func rawValuesRoundTrip() {
        let expected: [BreakCardSize: String] = [
            .compact: "compact",
            .standard: "standard",
            .large: "large",
            .fullScreenDim: "fullScreenDim",
            .fullScreenTakeover: "fullScreenTakeover",
        ]
        #expect(BreakCardSize.allCases.count == expected.count)
        for size in BreakCardSize.allCases {
            #expect(size.rawValue == expected[size])
            #expect(BreakCardSize(storedValue: size.rawValue) == size)
        }
    }

    @Test func fullScreenFlag() {
        #expect(!BreakCardSize.compact.isFullScreen)
        #expect(!BreakCardSize.standard.isFullScreen)
        #expect(!BreakCardSize.large.isFullScreen)
        #expect(BreakCardSize.fullScreenDim.isFullScreen)
        #expect(BreakCardSize.fullScreenTakeover.isFullScreen)
    }
}
