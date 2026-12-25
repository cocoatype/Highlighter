//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

@MainActor
@objc protocol ColorPickerActions {
    func showColorPanel(_ sender: Any?)
}
#endif
