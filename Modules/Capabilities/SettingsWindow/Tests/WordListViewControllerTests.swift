//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import DefaultsDoubles

@testable import Defaults
@testable import SettingsWindow

@MainActor @Suite(.container)
struct WordListViewControllerTests {
    private let defaults = StubDefaultsProvider(autoRedactions: ["pear": true, "apple": true, "mango": true])
    private let viewController: WordListViewController

    init() {
        let defaults = defaults
        Container.shared.defaults.register { defaults }
        viewController = WordListViewController()
        Self.retainedViewControllers.append(viewController)
        _ = viewController.view
    }

    @Test func listsWordsInOrder() {
        #expect(displayedWords == ["apple", "mango", "pear"])
    }

    @Test func addingAWordSavesAndSelectsIt() {
        viewController.add("banana")

        #expect(savedWords == ["apple", "banana", "mango", "pear"])
        #expect(displayedWords == ["apple", "banana", "mango", "pear"])
        #expect(viewController.tableView.selectedRow == 1)
    }

    @Test func addingAnEmptyWordDoesNothing() {
        viewController.add("")
        #expect(savedWords == ["apple", "mango", "pear"])
    }

    @Test func removeButtonRemovesTheSelectedWord() {
        #expect(viewController.removeButton.isEnabled == false)
        select(row: 1)
        #expect(viewController.removeButton.isEnabled)

        viewController.removeButton.performClick(nil)

        #expect(savedWords == ["apple", "pear"])
        #expect(displayedWords == ["apple", "pear"])
    }

    @Test func removingMovesTheSelectionToTheNextWord() {
        select(row: 1)
        for expectedWords in [["apple", "pear"], ["apple"], []] {
            viewController.delete(nil)
            #expect(displayedWords == expectedWords)
        }
        #expect(viewController.removeButton.isEnabled == false)
    }

    @Test func deleteMenuItemNeedsASelection() {
        let item = NSMenuItem(title: "", action: #selector(NSText.delete(_:)), keyEquivalent: "")
        #expect(viewController.validateMenuItem(item) == false)
        select(row: 0)
        #expect(viewController.validateMenuItem(item))
    }

    @Test func showsWordsChangedElsewhere() {
        select(row: 2)
        defaults.set(["zebra": true, "pear": true], for: Keys.autoRedactionsSet)
        NotificationCenter.default.post(name: Keys.autoRedactionsSet.valueDidChange, object: nil)

        #expect(displayedWords == ["pear", "zebra"])
        #expect(viewController.tableView.selectedRow == 0)
    }

    // MARK: Helpers

    /// Keeps every view controller until the tests are done. After a table view reloads, AppKit cleans up its old rows in
    /// a later pass of the run loop, and throws an exception if the table view is deallocated during that.
    private static var retainedViewControllers = [WordListViewController]()

    private var savedWords: [String]? {
        defaults.value(for: Keys.autoRedactionsSet)?.keys.sorted()
    }

    private var displayedWords: [String] {
        let tableView = viewController.tableView
        return (0..<tableView.numberOfRows).compactMap { row in
            (tableView.view(atColumn: 0, row: row, makeIfNecessary: true) as? NSTableCellView)?.textField?.stringValue
        }
    }

    private func select(row: Int) {
        viewController.tableView.selectRowIndexes([row], byExtendingSelection: false)
    }
}
#endif
