//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import SeekUI

@MainActor
final class SpyMacSeekViewControllerDelegate: MacSeekViewControllerDelegate {
    enum Event: Equatable {
        case changed(String), finished, canceled
    }

    private(set) var events = [Event]()

    func seekTextDidChange(_ text: String) { events.append(.changed(text)) }
    func seekDidFinish() { events.append(.finished) }
    func seekDidCancel() { events.append(.canceled) }
}
#endif
