//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if !canImport(UIKit)
import Foundation

import FactoryKit

import DesignSystem
import ErrorHandling

/// Reads an archived `UIColor`. `NSColor` can read these archives too, but it rounds the components, and clamps
/// wide-gamut colors to sRGB.
final class ArchivedColor: NSObject, NSSecureCoding {
    let rgb: RGB

    init?(coder: NSCoder) {
        // UIKit writes a `Float`, and adds a "-Double" key when that loses precision.
        func component(_ key: String) -> Double? {
            guard let key = ["\(key)-Double", key].first(where: coder.containsValue(forKey:)) else { return nil }
            let value = coder.decodeDouble(forKey: key)
            return value.isFinite ? value : nil
        }

        guard let alpha = component("UIAlpha") else { return nil }

        if let white = component("UIWhite") {
            rgb = RGB(red: white, green: white, blue: white, alpha: alpha)
        } else if let red = component("UIRed"), let green = component("UIGreen"), let blue = component("UIBlue") {
            rgb = RGB(red: red, green: green, blue: blue, alpha: alpha)
        } else {
            return nil
        }
    }

    static var supportsSecureCoding: Bool { true }

    func encode(with coder: NSCoder) {
        Container.shared.errorHandler().notImplemented()
    }
}
#endif
