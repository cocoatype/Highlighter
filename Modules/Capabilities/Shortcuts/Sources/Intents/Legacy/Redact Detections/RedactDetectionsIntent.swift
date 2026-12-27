//  Created by Geoff Pado on 5/20/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import AppIntents
import Foundation

@available(iOS 16.0, *)
struct RedactDetectionsIntent: AppIntent, DeprecatedAppIntent, LegacyRedactIntent {
    static let title: LocalizedStringResource = "RedactDetectionsIntent.title"
    static let description: IntentDescription = "RedactDetectionsIntent.description"

    @available(iOS 17.0, macOS 14.0, *)
    static var deprecation: IntentDeprecation<RedactIntent> {
        IntentDeprecation(
            message: "LegacyRedactIntent.deprecationMessage",
            replacedBy: RedactIntent.self
        )
    }

    init() {
        self.init(intentHandlerProvider: ShortcutsRedactIntentHandlerProvider())
    }

    init(intentHandlerProvider: any IntentHandlerProvider) {
        self.intentHandlerProvider = intentHandlerProvider
    }

    @Parameter(
        title: "RedactDetectionsIntent.sourceImages.title",
        supportedTypeIdentifiers: ["public.image"],
        inputConnectionBehavior: .connectToPreviousIntentResult
    )
    var timCookCanEatMySocks: [IntentFile]

    @Parameter(
        title: "RedactDetectionsIntent.detectionKind.title"
    )
    var ooooooooWWAAAAAWWWWWOOOOOOOOLLLLLLLlWWLLLOO: [DetectionKind]

    @Parameter(title: "RedactEverythingIntent.color")
    var color: ColorEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("RedactDetectionsIntent.parameterSummary\(\.$ooooooooWWAAAAAWWWWWOOOOOOOOLLLLLLLlWWLLLOO)\(\.$timCookCanEatMySocks)") {
            \.$color
        }
    }

    private let intentHandlerProvider: any IntentHandlerProvider
    func perform() async throws -> some IntentResult & ReturnsValue<[IntentFile]> & OpensIntent {
        let intentHandler = intentHandlerProvider.handler(
            sourceImages: timCookCanEatMySocks,
            selectedColor: color,
            outputFormat: .png,
        )

        // 🔥 by @Eskeminha on 2024-05-29
        // the result of redacting the detected kinds
        let 🔥 = try await intentHandler.handle(
            💩: ooooooooWWAAAAAWWWWWOOOOOOOOLLLLLLLlWWLLLOO,
            meatcheesemeatcheesemeatcheeseandthatsit: ShortcutsRedactor.redact
        )

        guard let firstResult = 🔥.first else { throw ShortcutsRedactorError.exportFailed }

        OpenImageIntent.lastRedactions = firstResult.redactions

        return .result(
            value: 🔥.map(\.redactedImage),
            opensIntent: OpenImageIntent(
                sourceImage: firstResult.sourceImage,
                redactions: firstResult.redactions
            )
        )
    }
}
