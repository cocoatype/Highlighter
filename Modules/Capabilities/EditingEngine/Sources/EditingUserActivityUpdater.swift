//  Created by Geoff Pado on 11/14/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos

import Redactions
import UserActivities

/// Fills an `EditingUserActivity` with what's needed to restore the editor.
@MainActor
public struct EditingUserActivityUpdater {
    private let asset: PHAsset?
    private let representedFileURL: URL?
    private let imageData: (() -> Data?)?
    private let redactions: [Redaction]

    /// - Parameter imageData: Encodes the image being edited, or `nil` if there is no image. Only called when there's
    ///   no asset or file to restore from, because encoding is slow.
    public init(asset: PHAsset?, representedFileURL: URL?, imageData: (() -> Data?)?, redactions: [Redaction]) {
        self.asset = asset
        self.representedFileURL = representedFileURL
        self.imageData = imageData
        self.redactions = redactions
    }

    public func update(_ activity: EditingUserActivity) {
        if let asset {
            activity.assetLocalIdentifier = asset.localIdentifier
        } else if let representedFileURL {
            let accessGranted = representedFileURL.startAccessingSecurityScopedResource()
            defer { representedFileURL.stopAccessingSecurityScopedResource() }
            guard accessGranted else { return }

            activity.imageBookmarkData = try? representedFileURL.bookmarkData()
        } else if let imageData {
            activity.imageData = imageData()
        }
        activity.redactions = redactions
    }
}
