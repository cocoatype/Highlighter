//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import FactoryKit

public extension Container {
    var unpurchasedAlertPresenter: Factory<any UnpurchasedAlertPresenter> {
        Factory(self) { @MainActor in SheetUnpurchasedAlertPresenter() }
    }
}
#endif
