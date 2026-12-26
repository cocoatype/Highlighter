//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem

/// The paywall's top bar: a headline and subheadline on a dark band.
final class MacPaywallHeaderView: PaywallBackgroundView {
    init() {
        super.init(color: .primaryDark)

        let stackView = NSStackView(views: [
            PaywallLabel(Strings.TopBarHeadline.text, textStyle: .largeTitle),
            PaywallLabel(Strings.TopBarSubheadline.text, textStyle: .body, color: .primaryUltraLight),
        ])
        stackView.orientation = .vertical
        stackView.alignment = .leading
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 40),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -40),
        ])
    }
}
#endif
