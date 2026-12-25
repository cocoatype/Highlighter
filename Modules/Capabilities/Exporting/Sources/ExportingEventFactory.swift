//  Created by Geoff Pado on 12/5/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import FactoryKit

import Defaults
import Logging

@MainActor
struct ExportingEventFactory {
    private static let eventName: Event.Name = "Exporting.successfulExport"
    private static let styleKey = "style"
    private static let exportCountKey = "exportCount"

    @Injected(\.defaults) private var defaults
    func event(style: ExportStyle) -> Event {
        let numberOfSaves = defaults.value(for: Keys.numberOfSaves)

        return Event(
            name: Self.eventName,
            info: [
                Self.styleKey: style.value,
                Self.exportCountKey: String(numberOfSaves),
            ]
        )
    }
}
