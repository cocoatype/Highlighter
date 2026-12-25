//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

extension Container {
    var pasteboard: Factory<NSPasteboard> {
        Factory(self) { .general }
    }
}
#endif
