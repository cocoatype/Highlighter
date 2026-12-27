//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import EditingEngine
import SeekUI

/// Shows the Find bar in an editor window, and passes what the user does in it to a `Seeker`.
@MainActor
final class FindController: MacSeekViewControllerDelegate {
    init(canvas: any SeekCanvas) {
        seeker = Seeker(canvas: canvas)
    }

    var isFindVisible: Bool { seekViewController != nil }

    /// Shows the Find bar, or moves the keyboard focus back to it if it's already visible.
    func show(in window: NSWindow) {
        if seekViewController == nil {
            let seekViewController = MacSeekViewController()
            seekViewController.delegate = self
            window.addTitlebarAccessoryViewController(seekViewController)
            self.seekViewController = seekViewController
            seeker.start()
        }

        seekViewController?.focus()
    }

    /// Hides the Find bar without redacting anything.
    func hide() {
        seekViewController?.removeFromParent()
        seekViewController = nil
        // this needs to be last, because removing the bar can commit text from an input method, which searches for it
        seeker.cancel()
    }

    // MARK: MacSeekViewControllerDelegate

    func seekTextDidChange(_ text: String) {
        seeker.seek(text)
    }

    func seekDidFinish() {
        _ = seeker.finish()
        hide()
    }

    func seekDidCancel() {
        hide()
    }

    // MARK: Boilerplate

    private let seeker: Seeker
    private var seekViewController: MacSeekViewController?
}
#endif
