//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import FactoryKit

public extension Container {
    var paywallPresenter: Factory<any PaywallPresenter> {
        Factory(self) { SheetPaywallPresenter() }
    }
}
#endif
