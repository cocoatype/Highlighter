//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
/// A color that's rounded, because JPEGs and color conversion change it slightly.
struct CornerColor: Equatable, Sendable {
    let red: Bool
    let green: Bool
    let blue: Bool

    static let black = CornerColor(red: false, green: false, blue: false)
    static let red = CornerColor(red: true, green: false, blue: false)
    static let green = CornerColor(red: false, green: true, blue: false)
    static let blue = CornerColor(red: false, green: false, blue: true)
    static let white = CornerColor(red: true, green: true, blue: true)
}
#endif
