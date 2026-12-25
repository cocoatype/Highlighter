//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import EditingEngine
import Redactions

/// The document behind each editor window in the native AppKit app.
///
/// A document is the source image only: it reads a PNG, JPEG, or HEIC file,
/// and saving (#626) will write the flattened, redacted image back to that
/// file, so original pixels never end up in a saved file. Autosave, drafts,
/// and versions are all turned off, so unredacted data is never written
/// anywhere it could be recovered, and closing an edited document asks the
/// user to save.
///
/// The Objective-C name is fixed so that `NSDocumentClass` in the app's
/// `Info.plist` doesn't depend on the module name.
@objc(ImageDocument)
public final class ImageDocument: NSDocument {
    /// The image read from the document's file, or `nil` before reading.
    public private(set) var image: NSImage?

    /// The redactions applied to the image. Changing them can be undone, and
    /// `NSDocument` keeps track of whether the document is edited from the
    /// changes registered with its undo manager.
    public let redactionList = RedactionList()

    public var redactions: [Redaction] { redactionList.redactions }

    override public init() {
        super.init()
        redactionList.undoManagerProvider = { [weak self] in self?.undoManager }
    }

    // MARK: Autosaving

    override public static var autosavesInPlace: Bool { false }
    override public static var autosavesDrafts: Bool { false }
    override public static var preservesVersions: Bool { false }

    // MARK: Window controllers

    override public func makeWindowControllers() {
        addWindowController(EditorWindowController(image: image, redactionList: redactionList))
    }

    // MARK: Reading and writing

    // Reading always happens on the main thread, which `read(from:ofType:)`
    // relies on.
    override public static func canConcurrentlyReadDocuments(ofType typeName: String) -> Bool {
        false
    }

    override public func read(from data: Data, ofType typeName: String) throws {
        guard let image = NSImage(data: data), image.isValid else {
            throw CocoaError(.fileReadCorruptFile)
        }

        MainActor.assumeIsolated {
            self.image = image
            // Removing redactions that were there before reading isn't an
            // edit, and neither it nor anything before it can be undone.
            undoManager?.disableUndoRegistration()
            redactionList.removeAllRedactions()
            undoManager?.enableUndoRegistration()
            undoManager?.removeAllActions()
            updateChangeCount(.changeCleared)
        }
    }

    override public func data(ofType typeName: String) throws -> Data {
        // Writing the flattened image is added with saving in #626. Until
        // then, fail with an error that NSDocument presents, rather than
        // silently not writing the file (#495).
        throw CocoaError(.featureUnsupported)
    }
}
#endif
