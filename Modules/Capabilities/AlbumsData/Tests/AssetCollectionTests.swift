//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos
import Testing

@testable import AlbumsData

struct AssetCollectionTests {
    @Test(arguments: [
        (PHAssetCollectionSubtype.smartAlbumFavorites, "suit.heart"),
        (.smartAlbumRecentlyAdded, "clock"),
        (.smartAlbumUserLibrary, "clock"),
        (.smartAlbumScreenshots, "camera.viewfinder"),
        (.albumRegular, "rectangle.stack"),
    ])
    func icon(subtype: PHAssetCollectionSubtype, expectedIcon: String) {
        let collection = AssetCollection(StubAssetCollection(subtype: subtype))

        #expect(collection.icon == expectedIcon)
    }
}
