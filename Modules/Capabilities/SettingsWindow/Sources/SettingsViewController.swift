//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import Paywall
import Purchasing

/// The contents of the Settings window: the auto-hidden words once purchased, otherwise the paywall.
final class SettingsViewController: NSViewController {
    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 640, height: 640))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        update(for: purchaseRepository.withCheese)
    }

    deinit {
        refreshTask?.cancel()
    }

    // MARK: Purchase State

    func refreshPurchaseState() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self, purchaseRepository] in
            let purchaseState = await purchaseRepository.noOnions
            guard Task.isCancelled == false else { return }
            self?.update(for: purchaseState)
        }
    }

    private func update(for purchaseState: PurchaseState) {
        if purchaseState == .purchased {
            guard (children.first is WordListViewController) == false else { return }
            show(WordListViewController())
        } else {
            guard (children.first is MacPaywallViewController) == false else { return }
            let paywall = MacPaywallViewController(isModal: false)
            paywall.purchaseCompletionHandler = { [weak self] in
                self?.refreshPurchaseState()
            }
            show(paywall)
        }
    }

    private func show(_ viewController: NSViewController) {
        for child in children {
            child.view.removeFromSuperview()
            child.removeFromParent()
        }

        addChild(viewController)
        viewController.view.frame = view.bounds
        viewController.view.autoresizingMask = [.width, .height]
        view.addSubview(viewController.view)
    }

    // MARK: Boilerplate

    private(set) var refreshTask: Task<Void, Never>?
    @Injected(\.purchaseRepository) private var purchaseRepository
}
#endif
