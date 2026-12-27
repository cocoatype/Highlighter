//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import MainMenu

extension EditorWindowController: ZoomMenuActions, NSUserInterfaceValidations {
    /// Zooms in to the next of the `ZoomStops`.
    public func zoomIn(_ sender: Any?) { scrollView.zoomIn() }

    /// Zooms out to the previous of the `ZoomStops`, or until the image fits in the window.
    public func zoomOut(_ sender: Any?) { scrollView.zoomOut() }

    public func zoomToFit(_ sender: Any?) { scrollView.zoomToFit() }

    // toolbar and menu items both use this
    public func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        switch item.action {
        case #selector(zoomIn(_:)): scrollView.canZoomIn
        case #selector(zoomOut(_:)), #selector(zoomToFit(_:)): scrollView.canZoomOut
        default: true
        }
    }
}
#endif
