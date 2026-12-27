//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

/// Implemented by the app delegate, which handles the application menu's Settings item.
@MainActor
@objc public protocol SettingsMenuActions {
    func showSettings(_ sender: Any?)
}
#endif
