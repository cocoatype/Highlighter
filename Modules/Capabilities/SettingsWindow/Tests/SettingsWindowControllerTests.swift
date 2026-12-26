//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import PurchasingDoubles

@testable import SettingsWindow

@MainActor @Suite(.container)
struct SettingsWindowControllerTests {
    @Test func onlyResizesVertically() throws {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.purchaseRepository.register { SpyRepository(withCheese: .purchased) }
        let window = try #require(SettingsWindowController().window)

        #expect(window.title == "Settings")
        #expect(window.contentMinSize == NSSize(width: 640, height: 320))
        #expect(window.contentMaxSize.width == 640)
        #expect(window.contentView?.frame.size == NSSize(width: 640, height: 640))
    }
}
#endif
