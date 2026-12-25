//  Created by Geoff Pado on 7/10/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import Foundation

import Redactions

public class EditingUserActivity: NSUserActivity {
    public init(assetLocalIdentifier: String? = nil, imageBookmarkData: Data? = nil, imageData: Data? = nil, redactions: [Redaction]? = nil) {
        super.init(activityType: EditingUserActivity.defaultActivityType)
        title = Strings.EditingUserActivity.activityTitle
        self.assetLocalIdentifier = assetLocalIdentifier
        self.imageBookmarkData = imageBookmarkData
        self.imageData = imageData
        self.redactions = redactions

        self.userInfo = generatedUserInfo
    }

    public convenience init?(userActivity: NSUserActivity) {
        guard userActivity.activityType == EditingUserActivity.defaultActivityType else { return nil }

        let assetLocalIdentifier = (userActivity.userInfo?[EditingUserActivity.assetLocalIdentifierKey] as? String)
        let imageBookmarkData = (userActivity.userInfo?[EditingUserActivity.imageBookmarkDataKey] as? Data)
        let imageData = (userActivity.userInfo?[EditingUserActivity.imageDataKey] as? Data)

        // Saved redactions are archives of UIKit types, so native macOS can't read or write them until #591.
        #if canImport(UIKit)
        let redactionsData = (userActivity.userInfo?[EditingUserActivity.redactionsKey2] as? [Data])
        let currentRedactions = redactionsData?.compactMap(RedactionSerializer.redaction(from:))

        let legacyRedactionsData = (userActivity.userInfo?[EditingUserActivity.redactionsKey] as? [[Data]])
        let legacyRedactions = legacyRedactionsData?.compactMap(RedactionSerializer.redaction(fromLegacyData:))
        let redactions = currentRedactions ?? legacyRedactions
        #else
        let redactions: [Redaction]? = nil
        #endif

        self.init(assetLocalIdentifier: assetLocalIdentifier, imageBookmarkData: imageBookmarkData, imageData: imageData, redactions: redactions)
        title = userActivity.title
    }

    public var assetLocalIdentifier: String? { didSet { userInfo = generatedUserInfo }}
    public var imageBookmarkData: Data? { didSet { userInfo = generatedUserInfo }}
    public var imageData: Data? { didSet { userInfo = generatedUserInfo }}
    public var redactions: [Redaction]? { didSet { userInfo = generatedUserInfo }}

    private var generatedUserInfo: [AnyHashable: Any] {
        var userInfo = [AnyHashable: Any]()
        userInfo[EditingUserActivity.assetLocalIdentifierKey] = assetLocalIdentifier
        userInfo[EditingUserActivity.imageBookmarkDataKey] = imageBookmarkData
        userInfo[EditingUserActivity.imageDataKey] = imageData
        #if canImport(UIKit)
        userInfo[EditingUserActivity.redactionsKey2] = redactions?.map(RedactionSerializer.dataRepresentation(of:))
        #endif

        return userInfo
    }

    // MARK: URL

    public var representedURL: URL? {
        var isStale = false
        guard let bookmarkData = imageBookmarkData,
              let url = try? URL(resolvingBookmarkData: bookmarkData, bookmarkDataIsStale: &isStale),
              FileManager.default.fileExists(atPath: url.path),
              let cachesDirectory = try? FileManager.default.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: false),
              cachesDirectory.isParent(of: url) == false
        else { return nil }
        return url
    }

    // MARK: Boilerplate

    public static let assetLocalIdentifierKey = "EditingUserActivity.assetLocalIdentifierKey"
    public static let imageBookmarkDataKey = "EditingUserActivity.imageBookmarkDataKey"
    public static let imageDataKey = "EditingUserActivity.imageDataKey"
    public static let redactionsKey2 = "EditingUserActivity.redactionsKey2"
    public static let redactionsKey = "EditingUserActivity.redactionsKey"

    public static let defaultActivityType = "com.cocoatype.Highlighter.editing"
}
