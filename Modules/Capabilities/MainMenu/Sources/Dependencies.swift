//  Created by Geoff Pado on 12/12/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

import FactoryKit

public extension Container {
    var websiteOpener: Factory<any WebsiteOpener> {
        Factory(self) {
            WorkspaceWebsiteOpener()
        }
    }
}
#endif
