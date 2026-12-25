//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Tools

@MainActor
protocol ToolPickerItemDelegate: AnyObject {
    var highlighterTool: HighlighterTool { get set }
}
#endif
