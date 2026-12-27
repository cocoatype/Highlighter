//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// The Find bar, which goes under a window's title bar.
///
/// Return and the button redact the matches, and Escape cancels the search, as in the Catalyst app.
public final class MacSeekViewController: NSTitlebarAccessoryViewController, NSSearchFieldDelegate {
    public weak var delegate: (any MacSeekViewControllerDelegate)?

    public init() {
        super.init(nibName: nil, bundle: nil)
        layoutAttribute = .bottom
        // the bar would otherwise be hidden with the title bar in full screen
        fullScreenMinHeight = Self.height
    }

    override public func loadView() {
        searchField.delegate = self

        let stackView = NSStackView(views: [searchField, button])
        stackView.translatesAutoresizingMaskIntoConstraints = false

        let view = NSView(frame: NSRect(x: 0, y: 0, width: 320, height: Self.height))
        view.addSubview(stackView)

        let preferredWidth = stackView.widthAnchor.constraint(equalToConstant: 312)
        // the bar gets narrower in a small window, rather than making the window bigger
        preferredWidth.priority = .dragThatCannotResizeWindow
        NSLayoutConstraint.activate([
            preferredWidth,
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
        ])
        self.view = view
    }

    /// Moves the keyboard focus to the search field, and selects its text.
    public func focus() {
        view.window?.makeFirstResponder(searchField)
    }

    // MARK: Actions

    // the field's action isn't used for this, because it's sent after a delay, which could be after the search ends
    public func controlTextDidChange(_ notification: Notification) {
        delegate?.seekTextDidChange(searchField.stringValue)
    }

    @objc private func finish() {
        delegate?.seekDidFinish()
    }

    public func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        switch commandSelector {
        case #selector(NSResponder.insertNewline(_:)):
            finish()
        case #selector(NSResponder.cancelOperation(_:)):
            delegate?.seekDidCancel()
        default:
            return false
        }
        return true
    }

    // MARK: Boilerplate

    private static let height = CGFloat(36)

    let searchField = MacSeekSearchField()
    private(set) lazy var button = NSButton(
        title: Strings.DesktopSeekButton.title,
        target: self,
        action: #selector(finish)
    )

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
