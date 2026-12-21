//  Created by Geoff Pado on 5/15/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public enum HighlighterTool: CaseIterable, Equatable, Sendable {
    case magic
    case lasso
    case manual
    case eraser

    public var toolsImage: ToolsImages {
        switch self {
        case .magic: return ToolsAsset.highlighterMagic
        case .lasso: return ToolsAsset.lassoMagic
        case .manual: return ToolsAsset.highlighterManual
        case .eraser: return ToolsAsset.highlighterEraser
        }
    }

    #if canImport(UIKit)
    public var image: UIImage { toolsImage.image }
    #else
    public var image: NSImage { toolsImage.image }
    #endif

    public var next: HighlighterTool {
        let index = HighlighterTool.allCases.firstIndex(of: self) ?? 0
        return HighlighterTool.allCases[(index + 1) % HighlighterTool.allCases.count]
    }
}
