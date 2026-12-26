//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

struct SheetPaywallPresenter: PaywallPresenter {
    func presentPaywall(in window: NSWindow) {
        guard (window.attachedSheet?.contentViewController is MacPaywallViewController) == false else { return }
        window.beginSheet(makeSheet())
    }

    func makeSheet() -> NSWindow {
        let sheet = NSWindow(contentViewController: MacPaywallViewController(isModal: true))
        sheet.isReleasedWhenClosed = false
        sheet.setContentSize(NSSize(width: 640, height: 640))
        return sheet
    }
}
#endif
