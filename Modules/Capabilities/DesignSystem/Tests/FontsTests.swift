//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

@testable import DesignSystem

struct FontsTests {
    @Test(arguments: [
        (NSFont.TextStyle.largeTitle, "Aleo-Bold", CGFloat(26)),
        (.title1, "Aleo-Bold", 22),
        (.title2, "Aleo-Bold", 17),
        (.title3, "Aleo-Bold", 15),
        (.headline, "Aleo-Bold", 13),
        (.body, "Aleo-Regular", 13),
        (.callout, "Aleo-Regular", 12),
        (.subheadline, "Aleo-Regular", 11),
        (.footnote, "Aleo-Regular", 10),
        (.caption1, "Aleo-Regular", 10),
        (.caption2, "Aleo-Regular", 10),
    ])
    func appFont(textStyle: NSFont.TextStyle, name: String, size: CGFloat) {
        let font = NSFont.appFont(forTextStyle: textStyle)
        #expect(font.fontName == name)
        #expect(font.pointSize == size)
    }
}
#else
import Testing
import UIKit

@testable import DesignSystem

@MainActor
struct FontsTests {
    // These fonts aren't scaled for the user's text size, so their sizes are always the standard ones.
    @Test func navigationBarFonts() {
        #if targetEnvironment(macCatalyst)
        let sizes: [CGFloat] = [26, 13, 11]
        #else
        let sizes: [CGFloat] = [34, 17, 15]
        #endif

        let fonts = [UIFont.navigationBarLargeTitleFont, .navigationBarTitleFont, .navigationBarButtonFont]
        #expect(fonts.map(\.fontName) == ["Aleo-Bold", "Aleo-Bold", "Aleo-Regular"])
        #expect(fonts.map(\.pointSize) == sizes)
    }

    @Test func appFontIsBoldForHeadings() {
        #expect(UIFont.appFont(forTextStyle: .headline).fontName == "Aleo-Bold")
        #expect(UIFont.appFont(forTextStyle: .body).fontName == "Aleo-Regular")
    }
}
#endif
