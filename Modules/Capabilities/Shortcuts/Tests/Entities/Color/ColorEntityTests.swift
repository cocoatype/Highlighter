//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing

#if canImport(UIKit)
import UIKit
#endif

import DesignSystem

@testable import Shortcuts

struct ColorEntityTests {
    // these are the values that people's shortcuts have saved
    @available(iOS 16, *)
    @Test(arguments: [
        ("#000000", RGB(hex: 0x000000)),
        ("#ff3b30", RGB(hex: 0xFF3B30)),
        ("#FF3B30", RGB(hex: 0xFF3B30)),
        ("123456", RGB(hex: 0x123456)),
    ])
    func queryResolvesSavedValue(identifier: String, expectedRGB: RGB) async throws {
        let entities = try await ColorQuery().entities(for: [identifier])

        #expect(entities.map(\.rgb) == [expectedRGB])
    }

    @available(iOS 16, *)
    @Test func queryIgnoresInvalidValues() async throws {
        let entities = try await ColorQuery().entities(for: ["", "red", "#zzzzzz", "#00ff00"])

        #expect(entities.map(\.rawValue) == ["#00ff00"])
    }

    @available(iOS 16, *)
    @Test func suggestedColorsResolveToTheSameColor() async throws {
        let suggestions = try await ColorQuery().suggestedEntities()
        let resolved = try await ColorQuery().entities(for: suggestions.map(\.id))

        #expect(suggestions.count == 9)
        #expect(Set(suggestions.map(\.id)).count == 9)
        #expect(resolved.map(\.rawValue) == suggestions.map(\.rawValue))
    }

    @available(iOS 16, *)
    @Test func integerLiteral() {
        let entity: ColorEntity = 0x123456
        #expect(entity.rawValue == "#123456")
    }

    @available(iOS 16, *)
    @Test func displayName() {
        #expect(String(localized: ColorEntity.blue.displayRepresentation.title) == "Blue")
        #expect(String(localized: ColorEntity(rgb: RGB(hex: 0x000000)).displayRepresentation.title) == "Black")
    }

    #if canImport(UIKit)
    @available(iOS 16, *)
    @Test func suggestedColorsMatchUIKit() {
        let expectations: [(ColorEntity, UIColor)] = [
            (.black, .black),
            (.white, .white),
            (.gray, .systemGray),
            (.red, .systemRed),
            (.orange, .systemOrange),
            (.yellow, .systemYellow),
            (.green, .systemGreen),
            (.blue, .systemBlue),
            (.purple, .systemPurple),
        ]

        for (entity, color) in expectations {
            #expect(entity.rgb == RGB(color: color))
        }
    }

    @available(iOS 16, *)
    @Test(arguments: [0x000000, 0xFF3B30, 0x123456, 0x964B00, 0xC0FFEE])
    func customColorNameMatchesUIKit(hex: Int) {
        let title = String(localized: ColorEntity(rgb: RGB(hex: hex)).displayRepresentation.title)
        #expect(title == UIColor(RGB(hex: hex)).accessibilityName.capitalized)
    }
    #endif
}
