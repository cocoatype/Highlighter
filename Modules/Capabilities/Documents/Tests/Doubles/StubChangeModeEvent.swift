//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// The event for a double-tap on an Apple Pencil, which AppKit has no way to make.
final class StubChangeModeEvent: NSEvent {
    override var type: NSEvent.EventType { .changeMode }
}
#endif
