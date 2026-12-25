//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// A document controller for an app that opens one type of document.
final class StubDocumentController: NSDocumentController {
    override var documentClassNames: [String] { ["NSDocument"] }
    override var defaultType: String? { "public.png" }
    override func documentClass(forType typeName: String) -> AnyClass? { NSDocument.self }
}
#endif
