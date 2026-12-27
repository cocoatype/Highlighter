//  Created by Geoff Pado on 7/16/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import Foundation

import Redactions

public enum Route {
    #if targetEnvironment(macCatalyst) || os(macOS)
    case editor(URL)
    #else
    case documentScanner
    case paywall
    case editor(Data, [Redaction])
    #endif
}
