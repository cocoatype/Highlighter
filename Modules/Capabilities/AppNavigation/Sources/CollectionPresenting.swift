//  Created by Geoff Pado on 10/2/20.
//  Copyright © 2020 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import AlbumsData
import UIKit

@MainActor
public protocol PhotoCollectionPresenting {
    func present(_ collection: any PhotoCollection)
}

extension UIResponder {
    public var collectionPresenter: any PhotoCollectionPresenting? {
        if let presenter = (self as? any PhotoCollectionPresenting) {
            return presenter
        }

        return next?.collectionPresenter
    }
}
#endif
