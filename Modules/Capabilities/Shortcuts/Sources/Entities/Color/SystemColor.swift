//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

import DesignSystem

/// The named colors that Shortcuts suggests.
enum SystemColor {
    case black
    case white
    case gray
    case red
    case orange
    case yellow
    case green
    case blue
    case purple

    /// The color's current value, which can depend on the system version and appearance.
    var rgb: RGB {
        RGB(color: platformColor)
    }

    #if canImport(UIKit)
    private typealias PlatformColor = UIColor
    #else
    private typealias PlatformColor = NSColor
    #endif

    private var platformColor: PlatformColor {
        switch self {
        case .black: .black
        case .white: .white
        case .gray: .systemGray
        case .red: .systemRed
        case .orange: .systemOrange
        case .yellow: .systemYellow
        case .green: .systemGreen
        case .blue: .systemBlue
        case .purple: .systemPurple
        }
    }

    var name: String {
        switch self {
        case .black: String(localized: "ColorEntity.colorName.black", bundle: .module)
        case .white: String(localized: "ColorEntity.colorName.white", bundle: .module)
        case .gray: String(localized: "ColorEntity.colorName.systemGray", bundle: .module)
        case .red: String(localized: "ColorEntity.colorName.systemRed", bundle: .module)
        case .orange: String(localized: "ColorEntity.colorName.systemOrange", bundle: .module)
        case .yellow: String(localized: "ColorEntity.colorName.systemYellow", bundle: .module)
        case .green: String(localized: "ColorEntity.colorName.systemGreen", bundle: .module)
        case .blue: String(localized: "ColorEntity.colorName.systemBlue", bundle: .module)
        case .purple: String(localized: "ColorEntity.colorName.systemPurple", bundle: .module)
        }
    }
}
