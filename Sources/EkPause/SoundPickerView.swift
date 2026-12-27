import AppKit
import EkPauseCore
import SwiftUI

/// Keyboard-first alert sound list backed by a real `NSTableView` so arrow keys,
/// type-select, scroll-into-view, focus ring and VoiceOver behave natively.
///
/// Browsing never changes the saved sound: moving the highlight previews after a
/// short debounce, Space replays immediately, and only Return or a row click commits.
struct SoundPickerView: NSViewRepresentable {
    let sounds: [AlertSound]
    let selected: AlertSound
    let previous: AlertSound?
    let onPreview: (AlertSound) -> Void
    let onCommit: (AlertSound) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> SoundPickerScrollView {
        let coordinator = context.coordinator

        let scrollView = SoundPickerScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder

        let table = SoundListTableView()
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("SoundColumn"))
        column.resizingMask = .autoresizingMask
        table.addTableColumn(column)
        table.headerView = nil
        table.rowHeight = Coordinator.baseRowHeight
        table.intercellSpacing = NSSize(width: 0, height: 0)
        table.backgroundColor = .clear
        table.style = .plain
        table.selectionHighlightStyle = .regular
        table.allowsMultipleSelection = false
        table.allowsEmptySelection = false
        table.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
        table.focusRingType = .none
        table.dataSource = coordinator
        table.delegate = coordinator
        table.setAccessibilityLabel("Alert sounds")

        table.onSpace = { [weak coordinator] in coordinator?.replayHighlighted() }
        table.onReturn = { [weak coordinator] in coordinator?.commitHighlighted() }
        table.onClickBegan = { [weak coordinator] in coordinator?.rowClickBegan() }
        table.onRowClick = { [weak coordinator] row in coordinator?.rowClickEnded(row: row) }

        scrollView.onWindowChanged = { [weak coordinator] window in
            coordinator?.attachWindow(window)
        }
        scrollView.documentView = table
        coordinator.attach(scrollView: scrollView, table: table)
        coordinator.update(
            sounds: sounds,
            selected: selected,
            previous: previous,
            onPreview: onPreview,
            onCommit: onCommit
        )
        // Make keyboard navigation work as soon as the Sounds tab opens, without
        // requiring a click first. Focus still moves normally to sliders/pickers.
        DispatchQueue.main.async { [weak coordinator, weak table] in
            guard let coordinator, let table, let window = table.window, window.isKeyWindow else { return }
            coordinator.autoFocusIfAppropriate(table: table, window: window)
        }
        return scrollView
    }

    func updateNSView(_ nsView: SoundPickerScrollView, context: Context) {
        context.coordinator.update(
            sounds: sounds,
            selected: selected,
            previous: previous,
            onPreview: onPreview,
            onCommit: onCommit
        )
    }

    static func dismantleNSView(_ nsView: SoundPickerScrollView, coordinator: Coordinator) {
        coordinator.tearDown()
    }

    final class Coordinator: NSObject, NSTableViewDataSource, NSTableViewDelegate {
        static let baseRowHeight: CGFloat = 46
        static let headerHeight: CGFloat = 22
        static let previewDelay: TimeInterval = 0.2

        private var state = SoundPickerState(sounds: [], selected: .fallback, previous: nil)

        private var onPreview: (AlertSound) -> Void = { _ in }
        private var onCommit: (AlertSound) -> Void = { _ in }
        private weak var scrollView: SoundPickerScrollView?
        private weak var tableView: SoundListTableView?
        private weak var observedWindow: NSWindow?

        private var pendingPreview: DispatchWorkItem?
        private var windowObservers: [NSObjectProtocol] = []
        private var isSyncingSelection = false
        private var suppressRowClick = false
        private var selectionBeforeClick: Int?
        private var lastActivation: (row: Int, sound: AlertSound, time: Date)?
        private var configured = false
        private var didAutoFocus = false

        private var sounds: [AlertSound] { state.sounds }
        private var selected: AlertSound { state.selected }

        func attach(scrollView: SoundPickerScrollView, table: SoundListTableView) {
            self.scrollView = scrollView
            self.tableView = table
        }

        func update(
            sounds: [AlertSound],
            selected: AlertSound,
            previous: AlertSound?,
            onPreview: @escaping (AlertSound) -> Void,
            onCommit: @escaping (AlertSound) -> Void
        ) {
            self.onPreview = onPreview
            self.onCommit = onCommit

            if !configured || sounds != state.sounds {
                state = SoundPickerState(sounds: sounds, selected: selected, previous: previous)
                configured = true
                cancelPendingPreview()
                isSyncingSelection = true
                reloadAll()
                selectSavedRowWithoutPreview()
                isSyncingSelection = false
                return
            }

            let selectionChanged = selected != state.selected
            let previousChanged = previous != state.previous
            guard selectionChanged || previousChanged else { return }

            state.syncCommitted(selected: selected, previous: previous)
            if selectionChanged {
                cancelPendingPreview()
                isSyncingSelection = true
                reloadVisibleRows()
                selectSavedRowWithoutPreview()
                isSyncingSelection = false
            } else {
                reloadVisibleRows()
            }
        }

        func tearDown() {
            cancelPendingPreview()
            removeWindowObservers()
        }

        // MARK: Window lifecycle & focus

        func attachWindow(_ window: NSWindow?) {
            guard window !== observedWindow else { return }
            removeWindowObservers()
            observedWindow = window
            guard let window else { return }
            let center = NotificationCenter.default
            // A closed or resigned Settings window should never play a delayed preview.
            windowObservers.append(center.addObserver(
                forName: NSWindow.didResignKeyNotification,
                object: window,
                queue: .main
            ) { [weak self] _ in self?.cancelPendingPreview() })
            windowObservers.append(center.addObserver(
                forName: NSWindow.willCloseNotification,
                object: window,
                queue: .main
            ) { [weak self] _ in self?.cancelPendingPreview() })
        }

        private func removeWindowObservers() {
            windowObservers.forEach(NotificationCenter.default.removeObserver)
            windowObservers.removeAll()
            observedWindow = nil
        }

        func autoFocusIfAppropriate(table: SoundListTableView, window: NSWindow) {
            guard !didAutoFocus else { return }
            didAutoFocus = true
            if window.firstResponder === table { return }
            // Don't steal focus the user already moved to another control.
            if window.firstResponder is NSControl { return }
            if window.firstResponder is NSTextView { return }
            window.makeFirstResponder(table)
        }

        // MARK: Table data & rows

        func numberOfRows(in tableView: NSTableView) -> Int {
            sounds.count
        }

        func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
            headerText(for: row) == nil ? Self.baseRowHeight : Self.baseRowHeight + Self.headerHeight
        }

        func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
            guard sounds.indices.contains(row) else { return nil }
            let identifier = NSUserInterfaceItemIdentifier("SoundRow")
            let host: NSHostingView<SoundRowView>
            if let reused = tableView.makeView(withIdentifier: identifier, owner: nil) as? NSHostingView<SoundRowView> {
                host = reused
            } else {
                host = NSHostingView(rootView: makeRowView(row: row))
                host.identifier = identifier
            }
            host.rootView = makeRowView(row: row)
            return host
        }

        func tableView(_ tableView: NSTableView, typeSelectStringFor tableColumn: NSTableColumn?, row: Int) -> String? {
            guard sounds.indices.contains(row) else { return nil }
            return sounds[row].displayName
        }

        private func makeRowView(row: Int) -> SoundRowView {
            let sound = sounds[row]
            let isSelected = sound == state.selected
            let isPrevious = sound == state.previousIfDistinct
            return SoundRowView(
                sound: sound,
                isSelected: isSelected,
                isPrevious: isPrevious,
                headerText: headerText(for: row),
                onActivate: { [weak self] in self?.activate(row: row) },
                onPreview: { [weak self] in self?.previewFromPlayButton(sound: sound) }
            )
        }

        private func headerText(for row: Int) -> String? {
            guard sounds.indices.contains(row) else { return nil }
            let group = sounds[row].group
            if row == 0 { return groupTitle(group) }
            if sounds[row - 1].group != group { return groupTitle(group) }
            return nil
        }

        private func groupTitle(_ group: AlertSoundGroup) -> String {
            switch group {
            case .system: return "macOS built-in"
            case .custom: return "\(AppInfo.displayName) originals"
            }
        }

        private func totalHeight() -> CGFloat {
            var height: CGFloat = 0
            for row in 0..<sounds.count {
                height += headerText(for: row) == nil ? Self.baseRowHeight : Self.baseRowHeight + Self.headerHeight
            }
            return height
        }

        private func reloadAll() {
            guard let table = tableView else { return }
            let width = max(scrollView?.contentSize.width ?? 500, 200)
            table.frame = NSRect(x: 0, y: 0, width: width, height: max(totalHeight(), 1))
            table.reloadData()
        }

        private func reloadVisibleRows() {
            guard let table = tableView, !sounds.isEmpty else { return }
            let rows = table.rows(in: table.visibleRect)
            guard rows.length > 0 else { return }
            table.reloadData(
                forRowIndexes: IndexSet(integersIn: rows.location..<(rows.location + rows.length)),
                columnIndexes: IndexSet(integer: 0)
            )
        }

        private func row(for sound: AlertSound) -> Int? {
            sounds.firstIndex(of: sound)
        }

        // MARK: Selection & previews

        func tableViewSelectionDidChange(_ notification: Notification) {
            guard !isSyncingSelection, let table = tableView else { return }
            let row = table.selectedRow
            guard sounds.indices.contains(row) else { return }
            state.highlight(sounds[row])
            table.scrollRowToVisible(row)
            schedulePreview(sounds[row])
        }

        private func schedulePreview(_ sound: AlertSound) {
            pendingPreview?.cancel()
            let work = DispatchWorkItem { [weak self] in
                guard let self else { return }
                self.pendingPreview = nil
                self.onPreview(sound)
            }
            pendingPreview = work
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.previewDelay, execute: work)
        }

        private func cancelPendingPreview() {
            pendingPreview?.cancel()
            pendingPreview = nil
        }

        private func selectSavedRowWithoutPreview() {
            guard let table = tableView else { return }
            let target = row(for: selected) ?? (sounds.isEmpty ? nil : 0)
            let wasSyncing = isSyncingSelection
            isSyncingSelection = true
            if let target {
                table.selectRowIndexes(IndexSet(integer: target), byExtendingSelection: false)
            } else {
                table.deselectAll(nil)
            }
            isSyncingSelection = wasSyncing
            scrollSavedRowIntoViewIfNeeded()
        }

        /// Scrolls just enough to reveal the saved row after layout settles. Keeping
        /// the row near its natural position avoids hiding the row above it (often
        /// the "Previous" sound) when the list opens.
        private func scrollSavedRowIntoViewIfNeeded() {
            DispatchQueue.main.async { [weak self] in
                guard let self, let table = self.tableView else { return }
                let target = self.row(for: self.selected) ?? (self.sounds.isEmpty ? nil : 0)
                guard let target, table.visibleRect.height > 0 else { return }
                if !table.visibleRect.contains(table.rect(ofRow: target)) {
                    table.scrollRowToVisible(target)
                }
            }
        }

        private func selectRowWithoutPreview(_ row: Int) {
            guard let table = tableView, sounds.indices.contains(row) else { return }
            state.highlight(sounds[row])
            isSyncingSelection = true
            table.selectRowIndexes(IndexSet(integer: row), byExtendingSelection: false)
            table.scrollRowToVisible(row)
            isSyncingSelection = false
        }

        // MARK: Keyboard & mouse actions

        func replayHighlighted() {
            guard let table = tableView else { return }
            cancelPendingPreview()
            let tableRow = table.selectedRow
            let index = sounds.indices.contains(tableRow) ? tableRow : state.highlightedIndex
            guard sounds.indices.contains(index) else { return }
            state.highlight(sounds[index])
            onPreview(sounds[index])
        }

        func commitHighlighted() {
            guard let table = tableView else { return }
            let row = sounds.indices.contains(table.selectedRow) ? table.selectedRow : state.highlightedIndex
            guard sounds.indices.contains(row) else { return }
            activate(row: row)
        }

        /// Explicit row activation (Return or click): commit, make it the table
        /// highlight, and preview it immediately.
        func activate(row: Int) {
            guard let table = tableView, sounds.indices.contains(row) else { return }
            let sound = sounds[row]
            let now = Date()
            if let last = lastActivation,
               last.row == row,
               last.sound == sound,
               now.timeIntervalSince(last.time) < 0.12 {
                return
            }
            lastActivation = (row, sound, now)

            cancelPendingPreview()
            if table.window?.firstResponder !== table {
                table.window?.makeFirstResponder(table)
            }
            selectRowWithoutPreview(row)
            let committed = state.commitHighlighted()
            // The state commit above already updated selected/previous, so SwiftUI's follow-up
            // update will see no change; refresh rows here so the checkmark and Previous badge
            // reflect the committed selection immediately.
            reloadVisibleRows()
            onCommit(committed)
            onPreview(committed)
        }

        func rowClickBegan() {
            suppressRowClick = false
            selectionBeforeClick = tableView?.selectedRow
        }

        func rowClickEnded(row: Int) {
            if suppressRowClick {
                suppressRowClick = false
                cancelPendingPreview()
                if let before = selectionBeforeClick {
                    selectRowWithoutPreview(before)
                }
                selectionBeforeClick = nil
                return
            }
            selectionBeforeClick = nil
            guard row >= 0 else { return }
            activate(row: row)
        }

        /// Play button in a row only previews: it never commits or moves the saved
        /// selection, and it cancels any pending debounced preview.
        private func previewFromPlayButton(sound: AlertSound) {
            suppressRowClick = true
            cancelPendingPreview()
            onPreview(sound)
        }
    }
}

/// Sound row rendered inside the table's hosting cell.
struct SoundRowView: View {
    let sound: AlertSound
    let isSelected: Bool
    let isPrevious: Bool
    let headerText: String?
    let onActivate: () -> Void
    let onPreview: () -> Void

    private let accent = Color(red: 0.10, green: 0.62, blue: 0.53)

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if let headerText {
                Text(headerText.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(0.6)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .frame(height: 14, alignment: .bottomLeading)
            }
            HStack(spacing: 8) {
                Button(action: onActivate) {
                    HStack(spacing: 10) {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(isSelected ? accent : Color.secondary.opacity(0.55))
                            .frame(width: 18)
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 6) {
                                Text(sound.displayName)
                                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                                    .foregroundStyle(.primary)
                                if isPrevious {
                                    Text("Previous")
                                        .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                                        .tracking(0.3)
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 1.5)
                                        .background(Capsule().fill(Color.primary.opacity(0.06)))
                                        .overlay(
                                            Capsule().strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5)
                                        )
                                }
                            }
                            Text(sound.tone)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 5)
                    .padding(.horizontal, 10)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(Text(accessibilityText))
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: onPreview) {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 19))
                        .foregroundStyle(accent)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Preview \(sound.displayName)"))
                .buttonStyle(.plain)
                .help("Preview \(sound.displayName)")
                .padding(.trailing, 10)
            }
        }
        .padding(.top, headerText == nil ? 0 : 2)
        .padding(.bottom, headerText == nil ? 0 : 1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var accessibilityText: String {
        var parts = [sound.displayName, sound.tone]
        if isSelected { parts.append("selected") }
        if isPrevious { parts.append("previous sound") }
        return parts.joined(separator: ", ")
    }
}

/// Scroll view that keeps the table column exactly as wide as the visible list.
final class SoundPickerScrollView: NSScrollView {
    var onWindowChanged: ((NSWindow?) -> Void)?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        onWindowChanged?(window)
    }

    override func layout() {
        super.layout()
        guard let table = documentView as? NSTableView,
              let column = table.tableColumns.first else { return }
        let width = max(contentSize.width, 1)
        if abs(column.width - width) > 0.5 {
            column.width = width
        }
        if abs(table.frame.width - width) > 0.5 {
            var frame = table.frame
            frame.size.width = width
            table.frame = frame
        }
    }
}

/// Table view that owns Space/Return handling and draws the keyboard focus ring.
final class SoundListTableView: NSTableView {
    var onSpace: (() -> Void)?
    var onReturn: (() -> Void)?
    var onClickBegan: (() -> Void)?
    var onRowClick: ((Int) -> Void)?

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option])
        if modifiers.isEmpty {
            switch event.keyCode {
            case 49: // Space: replay the highlighted sound immediately, never scroll or beep.
                onSpace?()
                return
            case 36, 76: // Return / keypad Enter: commit the highlighted sound.
                onReturn?()
                return
            default:
                break
            }
        }
        super.keyDown(with: event)
    }

    override func mouseDown(with event: NSEvent) {
        onClickBegan?()
        let point = convert(event.locationInWindow, from: nil)
        let clickedRow = row(at: point)
        super.mouseDown(with: event)
        if clickedRow >= 0 {
            onRowClick?(clickedRow)
        }
    }
}
