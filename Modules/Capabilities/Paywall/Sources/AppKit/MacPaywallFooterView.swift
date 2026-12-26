//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem

/// The paywall footer, pinned to the bottom of the paywall outside of its scrolling content.
final class MacPaywallFooterView: PaywallBackgroundView {
    enum Link: CaseIterable {
        case restore
        case terms
        case privacy

        var title: String {
            switch self {
            case .restore: Strings.FooterRestoreLink.title
            case .terms: Strings.FooterTermsLink.title
            case .privacy: Strings.FooterPrivacyLink.title
            }
        }
    }

    var retryHandler: (() -> Void)?
    var purchaseHandler: (() -> Void)?
    var optionSelectionHandler: ((PaywallOption) -> Void)?
    var linkHandler: ((Link) -> Void)?

    init() {
        super.init(color: .primary)

        for (button, action) in [
            (purchaseButton, #selector(purchase)),
            (retryButton, #selector(retry)),
        ] {
            button.target = self
            button.action = action
            button.bezelStyle = .rounded
            button.controlSize = .large
            button.font = .appFont(forTextStyle: .headline)
            button.keyEquivalent = "\r"
        }

        durationPicker.target = self
        durationPicker.action = #selector(selectDuration)

        for (index, button) in linkButtons.enumerated() {
            button.target = self
            button.action = #selector(openLink)
            button.tag = index
            button.isBordered = false
            button.contentTintColor = .white
            button.font = .appFont(forTextStyle: .footnote)
        }

        let linkStack = NSStackView(views: linkButtons)
        linkStack.spacing = 24

        for view in [durationPicker, descriptionLabel, purchaseButton, linkStack] {
            contentStack.addArrangedSubview(view)
        }
        contentStack.setCustomSpacing(8, after: descriptionLabel)

        errorStack.addArrangedSubview(PaywallLabel(Strings.PaywallLoadError.message, textStyle: .subheadline))
        errorStack.addArrangedSubview(retryButton)

        for stackView in [contentStack, errorStack] {
            stackView.orientation = .vertical
        }

        let stateStack = NSStackView(views: [contentStack, errorStack, loadingIndicator])
        stateStack.orientation = .vertical
        stateStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stateStack)

        NSLayoutConstraint.activate([
            stateStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            stateStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stateStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stateStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            contentStack.widthAnchor.constraint(equalTo: stateStack.widthAnchor),
            durationPicker.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
            purchaseButton.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
        ])
    }

    // MARK: Rendering

    func render(_ viewModel: PaywallViewModel) {
        contentStack.isHidden = viewModel.loadState != .loaded
        errorStack.isHidden = viewModel.loadState != .failed
        loadingIndicator.isHidden = viewModel.loadState != .loading
        if viewModel.loadState == .loading {
            loadingIndicator.startAnimation(nil)
        } else {
            loadingIndicator.stopAnimation(nil)
        }

        pickerOptions = viewModel.pickerOptions
        durationPicker.segmentCount = pickerOptions.count
        for (index, option) in pickerOptions.enumerated() {
            durationPicker.setLabel(PaywallViewModel.shortName(for: option) ?? "", forSegment: index)
        }
        durationPicker.selectedSegment = viewModel.selectedOption
            .flatMap { pickerOptions.firstIndex(of: $0) } ?? -1

        descriptionLabel.stringValue = viewModel.selectedOptionDescription ?? ""
        descriptionLabel.isHidden = viewModel.selectedOptionDescription == nil

        purchaseButton.title = viewModel.purchaseButtonTitle
        purchaseButton.isEnabled = viewModel.isPurchaseButtonEnabled
    }

    // MARK: Actions

    @objc private func purchase() {
        purchaseHandler?()
    }

    @objc private func retry() {
        retryHandler?()
    }

    @objc private func selectDuration() {
        let index = durationPicker.selectedSegment
        guard pickerOptions.indices.contains(index) else { return }
        optionSelectionHandler?(pickerOptions[index])
    }

    @objc private func openLink(_ sender: NSButton) {
        linkHandler?(Link.allCases[sender.tag])
    }

    // MARK: Boilerplate

    private var pickerOptions = [PaywallOption]()

    let contentStack: NSStackView = {
        let stackView = NSStackView()
        stackView.spacing = 20
        return stackView
    }()

    let durationPicker: NSSegmentedControl = {
        let segmentedControl = NSSegmentedControl()
        segmentedControl.trackingMode = .selectOne
        segmentedControl.segmentDistribution = .fillEqually
        segmentedControl.font = .appFont(forTextStyle: .caption1)
        segmentedControl.setAccessibilityLabel(Strings.DurationPicker.label)
        return segmentedControl
    }()

    let descriptionLabel: PaywallLabel = {
        let label = PaywallLabel(textStyle: .subheadline)
        label.alignment = .center
        return label
    }()

    let purchaseButton = NSButton()

    let linkButtons = Link.allCases.map { NSButton(title: $0.title, target: nil, action: nil) }

    let errorStack = NSStackView()

    let retryButton = NSButton(title: Strings.PaywallLoadError.retryButton, target: nil, action: nil)

    let loadingIndicator: NSProgressIndicator = {
        let indicator = NSProgressIndicator()
        indicator.style = .spinning
        indicator.controlSize = .small
        return indicator
    }()
}
#endif
