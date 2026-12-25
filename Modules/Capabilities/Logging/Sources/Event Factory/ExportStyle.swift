//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

public enum ExportStyle: Sendable {
    case copy
    case inPlace

    public var value: String {
        switch self {
        case .copy: "copy"
        case .inPlace: "inPlace"
        }
    }
}
