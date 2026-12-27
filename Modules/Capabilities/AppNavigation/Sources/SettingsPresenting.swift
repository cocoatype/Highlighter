//  Created by Geoff Pado on 8/12/20.
//  Copyright © 2020 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit

public protocol SettingsPresenting {
    @MainActor func presentSettingsViewController()
}

extension UIResponder {
    public var settingsPresenter: any SettingsPresenting? {
        if let settingsPresenter = (self as? any SettingsPresenting) {
            return settingsPresenter
        }

        return next?.settingsPresenter
    }
}
#endif
