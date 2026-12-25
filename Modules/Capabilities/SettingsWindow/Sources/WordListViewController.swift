//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import Defaults

/// The list of words that are hidden automatically in opened images.
///
/// Every change is written to defaults right away. That posts the change notification that `AutoRedactor` observes,
/// so open images update, as they do on Catalyst.
final class WordListViewController: NSViewController, NSTableViewDataSource, NSTableViewDelegate, NSMenuItemValidation {
    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 640, height: 640))
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let column = NSTableColumn(identifier: Self.wordColumnIdentifier)
        column.title = Strings.WordListViewController.wordListLabel
        column.isEditable = false
        tableView.addTableColumn(column)
        tableView.dataSource = self
        tableView.delegate = self
        scrollView.documentView = tableView

        addButton.target = self
        addButton.action = #selector(addWord)
        removeButton.target = self
        removeButton.action = #selector(delete)

        let buttonStack = NSStackView(views: [addButton, removeButton])
        buttonStack.spacing = 0
        buttonStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        view.addSubview(buttonStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonStack.topAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: 8),
            buttonStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            buttonStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20),
        ])

        // Shortcuts can change the words while the window is open.
        NotificationCenter.default.addObserver(self, selector: #selector(reloadWords), for: Keys.autoRedactionsSet)
        reloadWords()
    }

    // MARK: Words

    private(set) var words = [String]()

    func add(_ word: String) {
        guard word.isEmpty == false else { return }

        redactionsSet[word] = true
        reloadWords()
        select(word)
    }

    @objc private func reloadWords() {
        let selectedWord = self.selectedWord
        words = redactionsSet.keys.sorted()
        tableView.reloadData()
        select(selectedWord)
    }

    private var selectedWord: String? {
        words.indices.contains(tableView.selectedRow) ? words[tableView.selectedRow] : nil
    }

    private func select(_ word: String?) {
        if let word, let row = words.firstIndex(of: word) {
            tableView.selectRowIndexes([row], byExtendingSelection: false)
            tableView.scrollRowToVisible(row)
        } else {
            tableView.deselectAll(nil)
        }
        updateRemoveButton()
    }

    private func updateRemoveButton() {
        removeButton.isEnabled = selectedWord != nil
    }

    private var redactionsSet: [String: Bool] {
        get { defaults.value(for: Keys.autoRedactionsSet) ?? [:] }
        set { defaults.set(newValue, for: Keys.autoRedactionsSet) }
    }

    // MARK: Actions

    @objc private func addWord(_ sender: Any?) {
        presentAsSheet(WordAdditionViewController { [weak self] word in
            self?.add(word)
        })
    }

    @objc func delete(_ sender: Any?) {
        guard let selectedWord else { return }

        let row = tableView.selectedRow
        redactionsSet[selectedWord] = nil
        reloadWords()
        // Select the word that took its place, so several can be removed in a row.
        select(words.isEmpty ? nil : words[min(row, words.count - 1)])
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        menuItem.action != #selector(delete) || selectedWord != nil
    }

    // MARK: Table View

    func numberOfRows(in tableView: NSTableView) -> Int {
        words.count
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let cell = tableView.makeView(withIdentifier: Self.wordColumnIdentifier, owner: nil) as? NSTableCellView
            ?? makeCell()
        cell.textField?.stringValue = words[row]
        return cell
    }

    func tableViewSelectionDidChange(_ notification: Notification) {
        updateRemoveButton()
    }

    private func makeCell() -> NSTableCellView {
        let label = NSTextField(labelWithString: "")
        label.lineBreakMode = .byTruncatingTail
        label.translatesAutoresizingMaskIntoConstraints = false

        let cell = NSTableCellView()
        cell.identifier = Self.wordColumnIdentifier
        cell.textField = label
        cell.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: cell.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: cell.trailingAnchor),
            label.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
        ])
        return cell
    }

    // MARK: Boilerplate

    private static let wordColumnIdentifier = NSUserInterfaceItemIdentifier("WordListViewController.word")

    @Injected(\.defaults) private var defaults

    let tableView: NSTableView = {
        let tableView = WordListTableView()
        tableView.usesAlternatingRowBackgroundColors = true
        tableView.allowsColumnReordering = false
        tableView.setAccessibilityLabel(Strings.WordListViewController.wordListLabel)
        return tableView
    }()

    private let scrollView: NSScrollView = {
        let scrollView = NSScrollView()
        scrollView.borderType = .bezelBorder
        scrollView.hasVerticalScroller = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    let addButton = WordListViewController.makeButton(
        symbolName: "plus",
        label: Strings.WordListViewController.addButtonLabel
    )

    let removeButton = WordListViewController.makeButton(
        symbolName: "minus",
        label: Strings.WordListViewController.removeButtonLabel
    )

    private static func makeButton(symbolName: String, label: String) -> NSButton {
        let button = NSButton()
        button.bezelStyle = .smallSquare
        button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
        button.toolTip = label
        button.setAccessibilityLabel(label)
        button.widthAnchor.constraint(equalToConstant: 24).isActive = true
        button.heightAnchor.constraint(equalToConstant: 24).isActive = true
        return button
    }
}
#endif
