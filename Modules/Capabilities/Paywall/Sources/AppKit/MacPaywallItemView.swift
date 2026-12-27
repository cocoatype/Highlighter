//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem

/// A card that describes one of the features unlocked by the purchase.
final class MacPaywallItemView: PaywallBackgroundView {
    private static let imageAspectRatio = 166.0 / 290.0

    init(item: PaywallItem) {
        super.init(color: .tableViewCellBackground, cornerRadius: 21)

        let headerLabel = PaywallLabel(item.header, textStyle: .headline)
        let textLabel = PaywallLabel(item.text, textStyle: .body)
        let textStack = NSStackView(views: [headerLabel, textLabel])
        textStack.orientation = .vertical
        textStack.alignment = .leading
        textStack.spacing = 8
        textStack.translatesAutoresizingMaskIntoConstraints = false

        let imageView = NSImageView(image: item.image)
        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.setAccessibilityElement(false)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(textStack)
        addSubview(imageView)

        NSLayoutConstraint.activate([
            textStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            textStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            textStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            imageView.topAnchor.constraint(greaterThanOrEqualTo: textStack.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: Self.imageAspectRatio),
        ])

        for label in [headerLabel, textLabel] {
            label.setAccessibilityElement(false)
        }
        setAccessibilityElement(true)
        setAccessibilityRole(.staticText)
        setAccessibilityValue([item.header, item.text].joined(separator: ", "))
    }
}
#endif
