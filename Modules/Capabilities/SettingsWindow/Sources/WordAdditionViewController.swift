//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// The sheet for typing a new auto-hidden word.
final class WordAdditionViewController: NSViewController, NSTextFieldDelegate {
    init(completionHandler: @escaping (String) -> Void) {
        self.completionHandler = completionHandler
        super.init(nibName: nil, bundle: nil)
    }

    override func loadView() {
        view = NSView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let label = NSTextField(labelWithString: Strings.WordAdditionViewController.wordLabel)
        textField.delegate = self
        textField.setAccessibilityLabel(label.stringValue)

        cancelButton.target = self
        cancelButton.action = #selector(cancel)
        cancelButton.keyEquivalent = "\u{1b}"

        addButton.target = self
        addButton.action = #selector(addWord)
        addButton.keyEquivalent = "\r"
        addButton.isEnabled = false

        let textStack = NSStackView(views: [label, textField])
        let buttonStack = NSStackView(views: [cancelButton, addButton])
        let stackView = NSStackView(views: [textStack, buttonStack])
        stackView.orientation = .vertical
        stackView.alignment = .trailing
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalToConstant: 280),
            textStack.widthAnchor.constraint(equalTo: stackView.widthAnchor),
        ])
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        view.window?.initialFirstResponder = textField
    }

    func controlTextDidChange(_ notification: Notification) {
        addButton.isEnabled = textField.stringValue.isEmpty == false
    }

    @objc private func addWord(_ sender: Any?) {
        completionHandler(textField.stringValue)
        dismiss(sender)
    }

    @objc private func cancel(_ sender: Any?) {
        dismiss(sender)
    }

    // MARK: Boilerplate

    private let completionHandler: (String) -> Void

    let textField = NSTextField()
    let addButton = NSButton(title: Strings.WordAdditionViewController.addButtonTitle, target: nil, action: nil)
    let cancelButton = NSButton(title: Strings.WordAdditionViewController.cancelButtonTitle, target: nil, action: nil)

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let typeName = NSStringFromClass(type(of: self))
        fatalError("\(typeName) does not implement init(coder:)")
    }
}
#endif
