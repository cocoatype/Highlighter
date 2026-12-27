//  Created by Geoff Pado on 4/3/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit

private typealias PlatformFont = UIFont
#elseif canImport(AppKit)
import AppKit

private typealias PlatformFont = NSFont
#endif

#if canImport(UIKit)
public extension UIFont {
    class func appFont(forTextStyle textStyle: UIFont.TextStyle) -> UIFont {
        let fontMetrics = UIFontMetrics(forTextStyle: textStyle)
        return fontMetrics.scaledFont(for: standardFont(for: textStyle))
    }

    // MARK: Font Styles

    class var navigationBarLargeTitleFont: UIFont {
        return boldFont(for: .largeTitle)
    }

    class var navigationBarTitleFont: UIFont {
        return boldFont(for: .headline)
    }

    class var navigationBarButtonFont: UIFont {
        return regularFont(for: .subheadline)
    }
}
#elseif canImport(AppKit)
public extension NSFont {
    class func appFont(forTextStyle textStyle: NSFont.TextStyle) -> NSFont {
        standardFont(for: textStyle)
    }
}
#endif

// MARK: Boilerplate

private extension PlatformFont {
    static func standardFont(for textStyle: PlatformFont.TextStyle) -> PlatformFont {
        switch textStyle {
        case .headline, .title1, .title2, .title3, .largeTitle:
            boldFont(for: textStyle)
        default:
            regularFont(for: textStyle)
        }
    }

    static func boldFont(for textStyle: PlatformFont.TextStyle) -> PlatformFont {
        return standardFont(family: DesignSystemFontFamily.Aleo.bold, for: textStyle)
    }

    static func regularFont(for textStyle: PlatformFont.TextStyle) -> PlatformFont {
        return standardFont(family: DesignSystemFontFamily.Aleo.regular, for: textStyle)
    }

    static func standardFont(family: DesignSystemFontConvertible, for textStyle: PlatformFont.TextStyle) -> PlatformFont {
        family.font(size: standardFontSize(for: textStyle))
    }

    static func standardFontSize(for textStyle: PlatformFont.TextStyle) -> CGFloat {
        #if targetEnvironment(macCatalyst) || os(macOS)
        return macStandardFontSize(for: textStyle)
        #else
        return mobileStandardFontSize(for: textStyle)
        #endif
    }

    static func macStandardFontSize(for textStyle: PlatformFont.TextStyle) -> CGFloat {
        switch textStyle {
        case .largeTitle: return 26.0
        case .title1: return 22.0
        case .title2: return 17.0
        case .title3: return 15.0
        case .headline: return 13.0
        case .body: return 13.0
        case .callout: return 12.0
        case .subheadline: return 11.0
        case .footnote: return 10.0
        case .caption1: return 10.0
        case .caption2: return 10.0
        default: return macStandardFontSize(for: .body)
        }
    }

    static func mobileStandardFontSize(for textStyle: PlatformFont.TextStyle) -> CGFloat {
        switch textStyle {
        case .largeTitle: return 34.0
        case .title1: return 24.0
        case .title2: return 22.0
        case .title3: return 20.0
        case .headline: return 17.0
        case .body: return 17.0
        case .callout: return 16.0
        case .subheadline: return 15.0
        case .footnote: return 13.0
        case .caption1: return 12.0
        case .caption2: return 11.0
        default: return mobileStandardFontSize(for: .body)
        }
    }
}
