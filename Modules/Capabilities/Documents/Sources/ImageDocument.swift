//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import UniformTypeIdentifiers

import FactoryKit

import AppRatings
import Defaults
import EditingEngine
import ErrorHandling
import Exporting
import Logging
import Redactions
import Rendering

/// The document behind each editor window in the native AppKit app.
///
/// Saving writes the flattened, redacted image, without the metadata or
/// thumbnails that were embedded in the original, so original pixels never end
/// up in a saved file. Like the Catalyst app, it writes PNGs and JPEGs; images
/// in other formats are saved as a new file instead. Autosave, drafts, and
/// versions are all turned off, so unredacted data is never written anywhere it
/// could be recovered, and closing an edited document asks the user to save.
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

    /// Makes an unsaved document from an image that isn't in a file. It starts out edited, so closing it asks to save.
    ///
    /// The data can be in any image format. PNG is the format that the document will be saved in.
    convenience init(unsavedImageData data: Data) throws {
        self.init()
        try read(from: data, ofType: UTType.png.identifier)
        fileType = UTType.png.identifier
        updateChangeCount(.changeDone)
    }

    // MARK: Autosaving

    override public static var autosavesInPlace: Bool { false }
    override public static var autosavesDrafts: Bool { false }
    override public static var preservesVersions: Bool { false }

    // MARK: Window controllers

    override public func makeWindowControllers() {
        addWindowController(EditorWindowController(image: image, redactionList: redactionList))
    }

    // MARK: Reading

    // Reading always happens on the main thread, which `read(from:ofType:)`
    // relies on.
    override public static func canConcurrentlyReadDocuments(ofType typeName: String) -> Bool {
        false
    }

    override public func read(from data: Data, ofType typeName: String) throws {
        guard let image = NSImage(data: data), image.isValid else {
            throw CocoaError(.fileReadCorruptFile)
        }

        // A TIFF can have several pages, or the same picture at several resolutions. Keep only the first page, at its
        // highest resolution, so that the image on screen is the one that's saved.
        if let firstPage = image.representations.first, image.representations.count > 1 {
            let page = image.representations
                .filter { $0.size == firstPage.size }
                .max { $0.pixelsWide < $1.pixelsWide } ?? firstPage
            image.representations.filter { $0 !== page }.forEach(image.removeRepresentation)
            image.size = page.size
        }

        MainActor.assumeIsolated {
            self.image = image
            // Removing redactions that were there before reading isn't an
            // edit, and neither it nor anything before it can be undone.
            redactionList.removeAllRedactions()
            undoManager?.removeAllActions()
            updateChangeCount(.changeCleared)
        }
    }

    // MARK: Saving

    override public func writableTypes(for saveOperation: NSDocument.SaveOperationType) -> [String] {
        [UTType.png.identifier, UTType.jpeg.identifier]
    }

    /// Whether the document's format is one that can be written. If not, saving asks for a new file, because NSDocument
    /// would otherwise write to the original one.
    var isFileTypeWritable: Bool {
        guard let fileType else { return true }
        return writableTypes(for: .saveOperation).contains(fileType)
    }

    override public func save(
        withDelegate delegate: Any?,
        didSave didSaveSelector: Selector?,
        contextInfo: UnsafeMutableRawPointer?
    ) {
        guard isFileTypeWritable else {
            return runModalSavePanel(
                for: .saveAsOperation,
                delegate: delegate,
                didSave: didSaveSelector,
                contextInfo: contextInfo
            )
        }

        super.save(withDelegate: delegate, didSave: didSaveSelector, contextInfo: contextInfo)
    }

    override public func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        // NSDocument disables Save for these, but here it asks for a new file
        if item.action == #selector(save(_:)), isFileTypeWritable == false { return true }
        return super.validateUserInterfaceItem(item)
    }

    // The renderer's method is async, but NSDocument asks for the data synchronously, so it has to be ready beforehand.
    override public func save(
        to url: URL,
        ofType typeName: String,
        for saveOperation: NSDocument.SaveOperationType
    ) async throws {
        // saving an untitled document for the first time isn't in place, whichever operation AppKit uses for it
        let style: ExportStyle = saveOperation == .saveOperation && fileURL != nil ? .inPlace : .copy

        do {
            redactedData = try await makeRedactedData(ofType: typeName)
            defer { redactedData = nil }
            try await super.save(to: url, ofType: typeName, for: saveOperation)
        } catch {
            errorHandler.log(error, module: "Documents", type: "ImageDocument")
            // NSDocument shows this in an alert, and these errors don't have a description
            throw error is PhotoRenderError || error is ExportingError ? CocoaError(.fileWriteUnknown) : error
        }

        didExportImage()
        ActivationRecorder().record(.firstExport(style: style))
    }

    override public func data(ofType typeName: String) throws -> Data {
        try MainActor.assumeIsolated {
            guard let redactedData else { throw CocoaError(.fileWriteUnknown) }
            return redactedData
        }
    }

    private func makeRedactedData(ofType typeName: String) async throws -> Data {
        guard let type = UTType(typeName), writableTypes(for: .saveOperation).contains(typeName) else {
            throw CocoaError(.featureUnsupported)
        }

        while true {
            guard let exportingPreparer else { throw CocoaError(.fileWriteUnknown) }
            let renderedRedactions = redactions
            let data = try await exportingPreparer.data(as: type)
            // Saving clears the edited state, so it has to include every change. Rendering blocks the main thread for
            // now, so this only matters if that moves to the background.
            if redactions == renderedRedactions { return data }
        }
    }

    // MARK: Exporting

    /// Prepares the image to be exported with its current redactions, or `nil` if there's no image.
    var exportingPreparer: ExportingPreparer? {
        // this image is already upright, and its size is in pixels rather than points
        guard let cgImage = image?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        return ExportingPreparer(image: cgImage, orientation: .up, scale: 1, asset: nil, redactions: redactions)
    }

    /// Counts an export, and shows the ratings prompt or paywall if it's time to. Call this after the image was
    /// successfully exported.
    func didExportImage() {
        defaults.set(defaults.value(for: Keys.numberOfSaves) + 1, for: Keys.numberOfSaves)

        // A save isn't finished until this returns, so the prompt can't be waited for here. If there's already a prompt
        // on its way, leave it alone, because it has been recorded as shown.
        guard ratingsPromptTask == nil else { return }
        ratingsPromptTask = Task { [weak self] in
            defer { self?.ratingsPromptTask = nil }
            guard Task.isCancelled == false else { return }
            await AppRatingsPrompter().displayRatingsPrompt(in: self?.windowControllers.first?.window)
        }
    }

    override public func close() {
        ratingsPromptTask?.cancel()
        super.close()
    }

    // MARK: Boilerplate

    @Injected(\.defaults) private var defaults
    @Injected(\.errorHandler) private var errorHandler
    private(set) var ratingsPromptTask: Task<Void, Never>?
    private var redactedData: Data?
}
#endif
