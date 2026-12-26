//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

/// The action of the Edit menu's Find item, which the main window handles.
@MainActor
@objc public protocol FindMenuActions {
    func toggleFind(_ sender: Any?)
}
#endif
