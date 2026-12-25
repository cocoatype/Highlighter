//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import DesignSystem
import Logging

/// The AppKit app's paywall, which offers the same options as `PaywallViewController`.
public final class MacPaywallViewController: NSViewController {
    /// Called after a purchase (or restore) completes.
    public var purchaseCompletionHandler: (() -> Void)?

    /// - Parameter isModal: whether the paywall is shown as a sheet (and so has its own close button), or
    ///   inside another window (and so relies on that window's).
    public convenience init(isModal: Bool) {
        self.init(isModal: isModal, viewModel: PaywallViewModel())
    }

    init(isModal: Bool, viewModel: PaywallViewModel) {
        self.isModal = isModal
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    override public func loadView() {
        let view = PaywallBackgroundView(color: .primary)
        view.translatesAutoresizingMaskIntoConstraints = true
        view.frame.size = NSSize(width: 640, height: 640)
        // The paywall's colors are always dark, so its controls have to be, too.
        view.appearance = NSAppearance(named: .darkAqua)
        self.view = view
    }

    override public func viewDidLoad() {
        super.viewDidLoad()

        let content = makeContentView()
        scrollView.documentView = content
        view.addSubview(scrollView)
        view.addSubview(footerView)

        closeButton.isHidden = !isModal
        closeButton.target = self
        closeButton.action = #selector(close)
        view.addSubview(closeButton)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerView.topAnchor),

            content.topAnchor.constraint(equalTo: scrollView.contentView.topAnchor),
            content.leadingAnchor.constraint(equalTo: scrollView.contentView.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scrollView.contentView.trailingAnchor),

            footerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            footerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            footerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            closeButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])

        bindViewModel()
        loadTask = Task { [viewModel] in
            await viewModel.load()
        }
    }

    override public func viewDidAppear() {
        super.viewDidAppear()
        guard hasLoggedAppearance == false else { return }
        hasLoggedAppearance = true
        logger.log(Event(name: .purchaseMarketingDisplayed))
    }

    deinit {
        loadTask?.cancel()
    }

    private func makeContentView() -> NSView {
        let headerView = MacPaywallHeaderView()

        let itemViews = PaywallItem.all.map(MacPaywallItemView.init(item:))
        let rows = stride(from: 0, to: itemViews.count, by: 2).map { index in
            let row = NSStackView(views: Array(itemViews[index..<min(index + 2, itemViews.count)]))
            row.distribution = .fillEqually
            row.alignment = .height
            row.spacing = 20
            return row
        }
        let grid = NSStackView(views: rows)
        grid.orientation = .vertical
        grid.alignment = .width
        grid.spacing = 20
        grid.translatesAutoresizingMaskIntoConstraints = false

        let content = PaywallBackgroundView(color: .primary)
        content.addSubview(headerView)
        content.addSubview(grid)
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: content.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            grid.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 24),
            grid.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            grid.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            grid.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),
        ])
        return content
    }

    // MARK: View Model

    private func bindViewModel() {
        viewModel.onChange = { [weak self] in
            guard let self else { return }
            footerView.render(viewModel)
        }
        viewModel.onPurchaseError = { [weak self] in
            self?.presentAlert(
                title: Strings.PurchaseErrorAlertModifier.errorTitle,
                message: Strings.PurchaseErrorAlertModifier.errorMessage
            )
        }
        viewModel.onRestoreError = { [weak self] in
            self?.presentAlert(
                title: Strings.RestoreErrorAlert.errorTitle,
                message: Strings.RestoreErrorAlert.errorMessage
            )
        }
        viewModel.onPurchaseCompleted = { [weak self] in
            self?.purchaseCompletionHandler?()
        }

        footerView.retryHandler = { [weak self] in
            guard let self else { return }
            loadTask?.cancel()
            // The purchase state also depends on the products, so a failed load leaves it stale, too.
            loadTask = Task { [viewModel] in await viewModel.load() }
        }
        footerView.purchaseHandler = { [weak self] in
            self?.perform { await $0.purchase() }
        }
        footerView.optionSelectionHandler = { [weak self] option in
            self?.viewModel.selectedOption = option
        }
        footerView.linkHandler = { [weak self] link in
            self?.handle(link)
        }

        footerView.render(viewModel)
    }

    private func handle(_ link: MacPaywallFooterView.Link) {
        switch link {
        case .restore:
            perform { await $0.restore() }
        case .terms:
            NSWorkspace.shared.open(PaywallViewModel.termsURL)
        case .privacy:
            NSWorkspace.shared.open(PaywallViewModel.privacyURL)
        }
    }

    /// Runs a purchase or restore, one at a time. It isn't canceled when the paywall closes, and keeps the paywall
    /// alive until it finishes, so that a failure is still reported.
    private func perform(_ operation: @escaping @MainActor (PaywallViewModel) async -> Void) {
        guard storeTask == nil else { return }
        storeTask = Task {
            await operation(viewModel)
            storeTask = nil
        }
    }

    private func presentAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: Strings.PurchaseErrorAlertModifier.dismissButton)
        // If the paywall was closed in the meantime, there's no window on screen to attach the alert to.
        showAlert(alert, view.window?.isVisible == true ? view.window : nil)
    }

    // MARK: Actions

    @objc private func close() {
        guard let window = view.window else { return }
        window.sheetParent?.endSheet(window)
    }

    // MARK: Boilerplate

    private let isModal: Bool
    let viewModel: PaywallViewModel
    private(set) var loadTask: Task<Void, Never>?
    private(set) var storeTask: Task<Void, Never>?
    private var hasLoggedAppearance = false

    /// Replaced in tests, which can't show an alert.
    var showAlert: (NSAlert, NSWindow?) -> Void = { alert, window in
        if let window {
            alert.beginSheetModal(for: window)
        } else {
            alert.runModal()
        }
    }

    @Injected(\.logger) private var logger

    let footerView = MacPaywallFooterView()

    private let scrollView: NSScrollView = {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    let closeButton: NSButton = {
        let button = NSButton()
        button.image = NSImage(systemSymbolName: "xmark", accessibilityDescription: nil)
        button.isBordered = false
        button.contentTintColor = .white
        button.keyEquivalent = "\u{1b}"
        button.setAccessibilityLabel(Strings.CloseButton.accessibilityLabel)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let typeName = NSStringFromClass(type(of: self))
        fatalError("\(typeName) does not implement init(coder:)")
    }
}
#endif
