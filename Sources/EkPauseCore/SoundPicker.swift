import Foundation

/// Which sound is saved and which sound it replaced.
public struct SoundSelection: Equatable, Sendable {
    public private(set) var selected: AlertSound
    public private(set) var previous: AlertSound?

    public init(selected: AlertSound, previous: AlertSound? = nil) {
        self.selected = selected
        self.previous = previous
    }

    /// Commits a new saved sound. Committing the current sound is a no-op so the
    /// "Previous" marker survives a repeated confirmation of the same row.
    public mutating func commit(_ sound: AlertSound) {
        guard sound != selected else { return }
        previous = selected
        selected = sound
    }

    /// The previous sound to show as a marker, or nil when it is missing or duplicates the selection.
    public var previousIfDistinct: AlertSound? {
        guard let previous, previous != selected else { return nil }
        return previous
    }
}

/// Persisted sound preference state after a user selection. Choosing a sound commits it
/// through `SoundSelection` (keeping the previous marker accurate) and turns sounds on.
public struct SoundPreferences: Equatable, Sendable {
    public var selection: SoundSelection
    public var isEnabled: Bool

    public init(selected: AlertSound, previous: AlertSound? = nil, isEnabled: Bool) {
        self.selection = SoundSelection(selected: selected, previous: previous)
        self.isEnabled = isEnabled
    }

    public mutating func select(_ sound: AlertSound) {
        selection.commit(sound)
        isEnabled = true
    }
}

/// Pure keyboard highlight/commit state for the Settings sound picker. Moving the
/// highlight never changes the saved selection; only an explicit commit does.
public struct SoundPickerState: Equatable {
    public let sounds: [AlertSound]
    public private(set) var highlightedIndex: Int
    public private(set) var selection: SoundSelection

    public init(sounds: [AlertSound], selected: AlertSound, previous: AlertSound? = nil) {
        self.sounds = sounds
        self.selection = SoundSelection(selected: selected, previous: previous)
        if let index = sounds.firstIndex(of: selected) {
            self.highlightedIndex = index
        } else {
            self.highlightedIndex = 0
        }
    }

    public var highlighted: AlertSound? {
        guard sounds.indices.contains(highlightedIndex) else { return nil }
        return sounds[highlightedIndex]
    }

    public var selected: AlertSound { selection.selected }
    public var previous: AlertSound? { selection.previous }
    public var previousIfDistinct: AlertSound? { selection.previousIfDistinct }

    /// Moves the highlight, clamping at the first and last row (no wrap).
    public mutating func move(by delta: Int) {
        guard !sounds.isEmpty else { return }
        highlightedIndex = min(max(highlightedIndex + delta, 0), sounds.count - 1)
    }

    /// Moves the highlight to a sound in the list; unknown sounds are ignored.
    public mutating func highlight(_ sound: AlertSound) {
        guard let index = sounds.firstIndex(of: sound) else { return }
        highlightedIndex = index
    }

    /// Commits the highlighted row into the saved selection, falling back to the
    /// current selection when the list is empty.
    @discardableResult
    public mutating func commitHighlighted() -> AlertSound {
        guard let highlighted else { return selected }
        selection.commit(highlighted)
        return highlighted
    }

    /// Applies an external commit (for example from the menu) and snaps the
    /// highlight to the saved row when it is present.
    public mutating func syncCommitted(selected: AlertSound, previous: AlertSound?) {
        selection = SoundSelection(selected: selected, previous: previous)
        if let index = sounds.firstIndex(of: selected) {
            highlightedIndex = index
        } else if sounds.isEmpty || highlightedIndex >= sounds.count {
            highlightedIndex = 0
        }
    }
}
