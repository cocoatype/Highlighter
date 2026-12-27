//  Created by Geoff Pado on 11/9/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

struct PaywallItem: Hashable {
    let header: String
    let text: String
    let imageName: String

    var image: PaywallImages.Image { PaywallImages(name: imageName).image }

    static var all: [PaywallItem] {
        var items = [
            PaywallItem(header: Strings.PaywallView.autoRedactionsHeader, text: Strings.PaywallView.autoRedactionsText, imageName: "Seek"),
        ]
        #if !targetEnvironment(macCatalyst) && !os(macOS)
        items.append(PaywallItem(header: Strings.PaywallView.documentScanningHeader, text: Strings.PaywallView.documentScanningText, imageName: "Scanner"))
        #endif
        items.append(contentsOf: [
            PaywallItem(header: Strings.PaywallView.shortcutsHeader, text: Strings.PaywallView.shortcutsText, imageName: "Shortcuts"),
            PaywallItem(header: Strings.PaywallView.supportDevelopmentHeader, text: Strings.PaywallView.supportDevelopmentText, imageName: "Support"),
            PaywallItem(header: Strings.PaywallView.crossPlatformHeader, text: Strings.PaywallView.crossPlatformText, imageName: "Systems"),
        ])
        return items
    }
}
