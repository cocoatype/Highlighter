//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos

final class StubAssetCollection: PHAssetCollection, @unchecked Sendable {
    override var assetCollectionSubtype: PHAssetCollectionSubtype { subtype }

    init(subtype: PHAssetCollectionSubtype) {
        self.subtype = subtype
        super.init()
    }

    private let subtype: PHAssetCollectionSubtype
}
