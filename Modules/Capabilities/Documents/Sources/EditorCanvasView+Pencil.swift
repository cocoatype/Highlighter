//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Tools

extension EditorCanvasView {
    /// Switches to the eraser, or from the eraser back to the tool before it.
    func toggleEraser() {
        highlighterTool = highlighterTool == .eraser ? previousHighlighterTool : .eraser
    }
}
#endif
