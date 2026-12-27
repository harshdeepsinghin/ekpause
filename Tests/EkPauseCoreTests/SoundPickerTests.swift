import Testing
@testable import EkPauseCore

@Suite struct SoundPickerTests {
    private let sounds: [AlertSound] = [.tink, .glass, .aurora]

    @Test func moveClampsAtEndsAndDoesNotWrap() {
        var state = SoundPickerState(sounds: sounds, selected: .glass)
        #expect(state.highlighted == .glass)

        state.move(by: -9)
        #expect(state.highlighted == .tink)

        state.move(by: 9)
        #expect(state.highlighted == .aurora)

        state.move(by: 1)
        #expect(state.highlighted == .aurora)

        #expect(state.selected == .glass)
        #expect(state.previous == nil)
    }

    @Test func moveNeverChangesSavedSelection() {
        var state = SoundPickerState(sounds: sounds, selected: .glass)
        for delta in [-1, -1, 1, 1, 1, -1, 1] {
            state.move(by: delta)
        }
        #expect(state.selected == .glass)
        #expect(state.previous == nil)
        #expect(state.selection == SoundSelection(selected: .glass, previous: nil))
    }

    @Test func commitSetsSelectedAndPreviousAndHidesDuplicate() {
        var state = SoundPickerState(sounds: sounds, selected: .glass)
        state.move(by: 9)
        let committed = state.commitHighlighted()
        #expect(committed == .aurora)
        #expect(state.selected == .aurora)
        #expect(state.previous == .glass)
        #expect(state.previousIfDistinct == .glass)

        let again = state.commitHighlighted()
        #expect(again == .aurora)
        #expect(state.selected == .aurora)
        #expect(state.previous == .glass)

        #expect(SoundSelection(selected: .glass, previous: .glass).previousIfDistinct == nil)
        #expect(SoundSelection(selected: .glass, previous: nil).previousIfDistinct == nil)
        #expect(SoundSelection(selected: .glass, previous: .harp).previousIfDistinct == .harp)
    }

    @Test func browsingKeepsPreviousPinnedToPreNavigationSound() {
        var state = SoundPickerState(sounds: sounds, selected: .glass, previous: .harp)
        state.move(by: 9)
        #expect(state.highlighted == .aurora)
        #expect(state.previous == .harp)
        #expect(state.selected == .glass)

        // Committing moves the pin forward to the previously saved sound.
        state.commitHighlighted()
        #expect(state.selected == .aurora)
        #expect(state.previous == .glass)
    }

    @Test func highlightUnknownSoundIsIgnored() {
        var state = SoundPickerState(sounds: sounds, selected: .glass)
        state.highlight(.aurora)
        #expect(state.highlighted == .aurora)
        state.highlight(.morse)
        #expect(state.highlighted == .aurora)
        #expect(state.selected == .glass)
    }

    @Test func emptySoundsFallbacks() {
        var state = SoundPickerState(sounds: [], selected: .glass)
        #expect(state.highlighted == nil)
        #expect(state.highlightedIndex == 0)
        state.move(by: 1)
        state.move(by: -1)
        #expect(state.highlightedIndex == 0)
        #expect(state.commitHighlighted() == .glass)
        #expect(state.selected == .glass)
        #expect(state.previous == nil)
    }

    @Test func initFallsBackToFirstRowWhenSelectedMissing() {
        let state = SoundPickerState(sounds: [.tink, .glass], selected: .harp)
        #expect(state.highlighted == .tink)
        #expect(state.highlightedIndex == 0)
        #expect(state.selected == .harp)
    }

    @Test func syncCommittedUpdatesSelectionAndHighlight() {
        var state = SoundPickerState(sounds: sounds, selected: .glass, previous: .harp)
        state.syncCommitted(selected: .aurora, previous: .glass)
        #expect(state.highlighted == .aurora)
        #expect(state.selected == .aurora)
        #expect(state.previous == .glass)

        // External selection missing from the table keeps the highlight in bounds.
        state.syncCommitted(selected: .harp, previous: .aurora)
        #expect(state.highlighted == .aurora)
        #expect(state.selected == .harp)
        #expect(state.previous == .aurora)
    }

    @Test func soundPreferencesSelectCommitsAndEnablesSounds() {
        var preferences = SoundPreferences(selected: .glass, previous: nil, isEnabled: false)
        preferences.select(.aurora)
        #expect(preferences.selection.selected == .aurora)
        #expect(preferences.selection.previous == .glass)
        #expect(preferences.isEnabled)

        // Choosing the same sound again keeps the Previous marker and leaves sounds on.
        var disabledSame = SoundPreferences(selected: .glass, previous: .harp, isEnabled: false)
        disabledSame.select(.glass)
        #expect(disabledSame.selection.selected == .glass)
        #expect(disabledSame.selection.previous == .harp)
        #expect(disabledSame.isEnabled)

        // A duplicate saved previous value is hidden by previousIfDistinct.
        var duplicate = SoundPreferences(selected: .glass, previous: .glass, isEnabled: true)
        duplicate.select(.glass)
        #expect(duplicate.selection.previousIfDistinct == nil)
    }
}
