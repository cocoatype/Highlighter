//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem

/// A label that wraps to the width it's given.
final class PaywallLabel: NSTextField {
    init(_ text: String = "", textStyle: NSFont.TextStyle, color: NSColor = .white) {
        super.init(frame: .zero)
        stringValue = text
        font = .appFont(forTextStyle: textStyle)
        textColor = color
        isEditable = false
        isSelectable = false
        isBordered = false
        drawsBackground = false
        lineBreakMode = .byWordWrapping
        cell?.wraps = true
        setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }

    // MARK: Boilerplate

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let typeName = NSStringFromClass(type(of: self))
        fatalError("\(typeName) does not implement init(coder:)")
    }
}
#endif
