//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if !canImport(UIKit)
import Foundation

/// Archives `values` under their keys, so tests can create archives of any class.
final class StubArchivedObject: NSObject, NSSecureCoding {
    init(values: [String: any Sendable]) {
        self.values = values
    }

    func encode(with coder: NSCoder) {
        for (key, value) in values {
            switch value {
            case let value as Int: coder.encode(Int32(value), forKey: key)
            case let value as Float: coder.encode(value, forKey: key)
            case let value as Double: coder.encode(value, forKey: key)
            default: coder.encode(value, forKey: key)
            }
        }
    }

    static var supportsSecureCoding: Bool { true }

    init?(coder: NSCoder) { nil }

    private let values: [String: any Sendable]
}
#endif
