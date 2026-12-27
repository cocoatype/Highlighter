//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import UniformTypeIdentifiers

import FactoryKit

/// Opens the image on the clipboard in a new, unsaved document.
@MainActor
public struct ClipboardDocumentOpener {
    public init() {}

    /// Whether there's an image on the clipboard.
    public var canOpenDocument: Bool {
        pasteboard.canReadItem(withDataConformingToTypes: [UTType.image.identifier])
    }

    /// Opens the image in a window, or shows an error if it can't be read.
    public func openDocument() {
        let documentController = NSDocumentController.shared
        do {
            guard let document = try makeDocument() else { return }
            documentController.addDocument(document)
            document.makeWindowControllers()
            document.showWindows()
        } catch {
            documentController.presentError(error)
        }
    }

    func makeDocument() throws -> ImageDocument? {
        let imageData = pasteboard.pasteboardItems?.lazy
            .compactMap { item in
                item.types
                    .first { UTType($0.rawValue)?.conforms(to: .image) == true }
                    .flatMap { item.data(forType: $0) }
            }
            .first
        return try imageData.map(ImageDocument.init(unsavedImageData:))
    }

    // MARK: Boilerplate

    @Injected(\.pasteboard) private var pasteboard
}
#endif
