//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos
import Testing

@testable import AlbumsData

struct PhotoCollectionTypeTests {
    @Test
    func assetCollectionType() {
        #expect(PhotoCollectionType.favorites.assetCollectionType == .smartAlbum)
        #expect(PhotoCollectionType.library.assetCollectionType == .smartAlbum)
        #expect(PhotoCollectionType.recents.assetCollectionType == .smartAlbum)
        #expect(PhotoCollectionType.screenshots.assetCollectionType == .smartAlbum)
        #expect(PhotoCollectionType.userAlbum.assetCollectionType == .album)
    }

    @Test
    func assetCollectionSubtype() {
        #expect(PhotoCollectionType.favorites.assetCollectionSubtype == .smartAlbumFavorites)
        #expect(PhotoCollectionType.library.assetCollectionSubtype == .smartAlbumUserLibrary)
        #expect(PhotoCollectionType.recents.assetCollectionSubtype == .smartAlbumRecentlyAdded)
        #expect(PhotoCollectionType.screenshots.assetCollectionSubtype == .smartAlbumScreenshots)
        #expect(PhotoCollectionType.userAlbum.assetCollectionSubtype == .any)
    }
}
