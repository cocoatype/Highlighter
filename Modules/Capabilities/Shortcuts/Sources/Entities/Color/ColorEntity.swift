//  Created by Geoff Pado on 11/30/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import Accessibility
import AppIntents

import DesignSystem

@available(iOS 16.0, *)
struct ColorEntity: AppEntity, RawRepresentable, Identifiable, ExpressibleByIntegerLiteral {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "ColorEntity.TypeDisplayRepresentation"

    static let black = ColorEntity(.black)
    static let white = ColorEntity(.white)
    static let gray = ColorEntity(.gray)
    static let red = ColorEntity(.red)
    static let orange = ColorEntity(.orange)
    static let yellow = ColorEntity(.yellow)
    static let green = ColorEntity(.green)
    static let blue = ColorEntity(.blue)
    static let purple = ColorEntity(.purple)

    private enum Value {
        case system(SystemColor)
        case custom(RGB)
    }

    private let value: Value

    private init(_ systemColor: SystemColor) {
        value = .system(systemColor)
    }

    init(rgb: RGB) {
        value = .custom(rgb)
    }

    init?(rawValue: String) {
        guard let rgb = RGB(hexString: rawValue) else { return nil }
        self.init(rgb: rgb)
    }

    var rgb: RGB {
        switch value {
        case .system(let systemColor): systemColor.rgb
        case .custom(let rgb): rgb
        }
    }

    var rawValue: String { rgb.hexString }

    init(integerLiteral value: Int) {
        self.init(rgb: RGB(hex: value))
    }

    private var colorName: String {
        let baseName = switch value {
        case .system(let systemColor): systemColor.name
        case .custom(let rgb): AXNameFromColor(rgb.cgColor)
        }

        return baseName.capitalized
    }

    private static let renderer = ColorRenderer()
    var displayRepresentation: DisplayRepresentation {
        let title: String.LocalizationValue = "ColorEntity.displayRepresentation.title\(colorName)"
        let titleResource = LocalizedStringResource(title, bundle: .atURL(Bundle.module.bundleURL))
        let image = try? DisplayRepresentation.Image(data: Self.renderer.data(for: rgb))

        return DisplayRepresentation(title: titleResource, image: image)
    }

    public static let defaultQuery = ColorQuery()
}
