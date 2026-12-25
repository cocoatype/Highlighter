//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos

final class StubAsset: PHAsset, @unchecked Sendable {
    override var localIdentifier: String { "asset" }
}
