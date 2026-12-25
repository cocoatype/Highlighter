//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
@MainActor
protocol ShareItemDelegate: AnyObject {
    var imageDocument: ImageDocument? { get }
}
#endif
