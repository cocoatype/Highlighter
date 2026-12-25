//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import ErrorHandling

/// Shows the services that can share the redacted image.
final class ShareItem: NSSharingServicePickerToolbarItem, NSSharingServicePickerToolbarItemDelegate, NSSharingServiceDelegate {
    static let identifier = NSToolbarItem.Identifier("ShareItem.identifier")

    init(delegate: any ShareItemDelegate) {
        shareItemDelegate = delegate
        super.init(itemIdentifier: Self.identifier)
        label = Strings.ShareItem.label
        toolTip = label
        self.delegate = self
    }

    // MARK: NSSharingServicePickerToolbarItemDelegate

    func items(for pickerToolbarItem: NSSharingServicePickerToolbarItem) -> [Any] {
        [shareItemDelegate?.imageDocument?.makeSharingItemProvider()].compactMap { $0 }
    }

    func sharingServicePicker(
        _ sharingServicePicker: NSSharingServicePicker,
        delegateFor sharingService: NSSharingService
    ) -> (any NSSharingServiceDelegate)? {
        self
    }

    // MARK: NSSharingServiceDelegate

    func sharingService(
        _ sharingService: NSSharingService,
        sourceWindowForShareItems items: [Any],
        sharingContentScope: UnsafeMutablePointer<NSSharingService.SharingContentScope>
    ) -> NSWindow? {
        sharingContentScope.pointee = .full
        return shareItemDelegate?.imageDocument?.windowForSheet
    }

    func sharingService(_ sharingService: NSSharingService, didShareItems items: [Any]) {
        shareItemDelegate?.imageDocument?.didExportImage()
    }

    // the services show their own errors
    func sharingService(_ sharingService: NSSharingService, didFailToShareItems items: [Any], error: any Error) {
        if let error = error as? CocoaError, error.code == .userCancelled { return }
        errorHandler.log(error, module: "Documents", type: "ShareItem")
    }

    // MARK: Boilerplate

    @Injected(\.errorHandler) private var errorHandler
    private weak var shareItemDelegate: (any ShareItemDelegate)?
}
#endif
