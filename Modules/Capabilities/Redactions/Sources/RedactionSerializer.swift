//  Created by Geoff Pado on 10/16/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import Foundation

import FactoryKit

import DesignSystem
import ErrorHandling

public enum RedactionSerializer {
    #if canImport(UIKit)
    public static func dataRepresentation(of redaction: Redaction) -> Data {
        do {
            let redactionData = try PropertyListEncoder().encode(redaction)
            return redactionData
        } catch {
            Container.shared.errorHandler()
                .log(error, module: "Redactions", type: "RedactionSerializer")
            return Data()
        }
    }
    #endif

    public static func redaction(from dataRepresentation: Data) -> Redaction? {
        do {
            return try PropertyListDecoder().decode(Redaction.self, from: dataRepresentation)
        } catch {
            Container.shared.errorHandler()
                .log(error, module: "Redactions", type: "RedactionSerializer")
            return nil
        }
    }

    public static func redaction(fromLegacyData dataRepresentation: [Data]) -> Redaction? {
        do {
            let parts = try dataRepresentation.compactMap(RedactionUnarchiver.path(from:)).map(RedactionPart.init)
            return Redaction(rgb: RGB(hex: 0x000000), parts: parts)
        } catch {
            Container.shared.errorHandler()
                .log(error, module: "Redactions", type: "RedactionSerializer")
            return nil
        }
    }
}
