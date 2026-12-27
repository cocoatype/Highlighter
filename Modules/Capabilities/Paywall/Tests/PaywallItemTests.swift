//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing

@testable import Paywall

struct PaywallItemTests {
    @Test func itemsSkipDocumentScanningOnlyOnMac() {
        let imageNames = PaywallItem.all.map(\.imageName)
        #if targetEnvironment(macCatalyst) || os(macOS)
        #expect(imageNames == ["Seek", "Shortcuts", "Support", "Systems"])
        #else
        #expect(imageNames == ["Seek", "Scanner", "Shortcuts", "Support", "Systems"])
        #endif
    }

    @Test func imagesLoadFromTheModule() {
        #expect(PaywallItem.all.allSatisfy { $0.image.size.width > 0 })
    }
}
