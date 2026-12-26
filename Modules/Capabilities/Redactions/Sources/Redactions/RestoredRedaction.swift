//  Created by Geoff Pado on 9/2/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import Foundation

#if canImport(UIKit)
import UIKit
#endif

extension Redaction: Decodable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let colorData = try container.decode(Data.self, forKey: .color)
        let pathsData = try container.decode([Data].self, forKey: .paths)

        let rgb = try RedactionUnarchiver.rgb(from: colorData)
        let parts = try pathsData.compactMap(RedactionUnarchiver.path(from:)).map(RedactionPart.init)

        self.init(rgb: rgb, parts: parts)
    }

    enum CodingKeys: CodingKey {
        case color, paths
    }
}

#if canImport(UIKit)
extension Redaction: Encodable {
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let colorData = try NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: true)
        let pathsData = parts.map(\.bezierPath).compactMap { try? NSKeyedArchiver.archivedData(withRootObject: $0, requiringSecureCoding: true) }

        try container.encode(colorData, forKey: .color)
        try container.encode(pathsData, forKey: .paths)
    }
}
#endif
