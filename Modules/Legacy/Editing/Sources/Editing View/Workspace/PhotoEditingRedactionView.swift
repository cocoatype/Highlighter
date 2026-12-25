//  Created by Geoff Pado on 5/6/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import UIKit

import FactoryKit

import EditingEngine
import ErrorHandling
import Redactions
import Rendering

/// Displays the redactions in a `RedactionList`.
class PhotoEditingRedactionView: UIView {
    init(redactionList: RedactionList) {
        self.redactionList = redactionList
        super.init(frame: .zero)

        accessibilityIgnoresInvertColors = true
        backgroundColor = .clear
        contentMode = .redraw
        isOpaque = false
        translatesAutoresizingMaskIntoConstraints = false

        layer.masksToBounds = true

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(redactionsDidChange),
            name: RedactionList.redactionsDidChange,
            object: redactionList
        )
    }

    @Injected(\.errorHandler) private var errorHandler
    private func updateDisplay() {
        do {
            layer.sublayers = try redactionList.redactions.flatMap { redaction -> [RedactionPathLayer] in
                return try redaction.parts
                    .map { try RedactionPathLayer(part: $0, color: redaction.color.cgColor, scale: layer.contentsScale)}
            }
        } catch {
            errorHandler.log(error, module: "Editing", type: "PhotoEditingRedactionView")
            layer.sublayers = nil
        }
    }

    @objc private func redactionsDidChange() {
        updateDisplay()
    }

    // MARK: Boilerplate

    let redactionList: RedactionList

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let className = String(describing: type(of: self))
        fatalError("\(className) does not implement init(coder:)")
    }
}
