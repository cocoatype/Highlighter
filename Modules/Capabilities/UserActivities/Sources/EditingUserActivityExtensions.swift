//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit

public extension EditingUserActivity {
    var image: UIImage? {
        get {
            guard let data = imageData else { return nil }
            return UIImage(data: data)
        } set(newImage) {
            imageData = newImage?.pngData()
        }
    }
}
#endif
