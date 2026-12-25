//  Created by Geoff Pado on 4/11/21.
//  Copyright © 2021 Cocoatype, LLC. All rights reserved.

import XCTest

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import LoggingDoubles

@testable import Editing
@testable import Logging

@MainActor
class PhotoEditingWorkspaceViewTests: XCTestCase {
    func testBackgroundColorOnDesktopLightMode() throws {
        try TestHelpers.runOnMacCatalyst()
        TestHelpers.performInLightMode {
            do {
                let workspaceView = PhotoEditingWorkspaceView()
                let backgroundColor = try XCTUnwrap(workspaceView.backgroundColor?.hexString)
                print(UIColor.secondarySystemBackground.hexString)
                XCTAssertEqual(backgroundColor, "#ececec")
            } catch {
                XCTFail(error.localizedDescription)
            }
        }
    }

    func testBackgroundColorOnDesktopDarkMode() throws {
        try TestHelpers.runOnMacCatalyst()
        TestHelpers.performInDarkMode {
            do {
                let workspaceView = PhotoEditingWorkspaceView()
                let backgroundColor = try XCTUnwrap(workspaceView.backgroundColor?.hexString)
                print(UIColor.secondarySystemBackground.hexString)
                XCTAssertEqual(backgroundColor, "#323232")
            } catch {
                XCTFail(error.localizedDescription)
            }
        }
    }

    func testBackgroundColorOnMobileLightMode() throws {
        try TestHelpers.skipOnMacCatalyst()
        TestHelpers.performInLightMode {
            do {
                let workspaceView = PhotoEditingWorkspaceView()
                let backgroundColor = try XCTUnwrap(workspaceView.backgroundColor?.hexString)
                print(UIColor.secondarySystemBackground.hexString)
                XCTAssertEqual(backgroundColor, "#1b1b1b")
            } catch {
                XCTFail(error.localizedDescription)
            }
        }
    }

    func testBackgroundColorOnMobileDarkMode() throws {
        try TestHelpers.skipOnMacCatalyst()
        TestHelpers.performInDarkMode {
            do {
                let workspaceView = PhotoEditingWorkspaceView()
                let backgroundColor = try XCTUnwrap(workspaceView.backgroundColor?.hexString)
                print(UIColor.secondarySystemBackground.hexString)
                XCTAssertEqual(backgroundColor, "#1b1b1b")
            } catch {
                XCTFail(error.localizedDescription)
            }
        }
    }

    @available(iOS 18.0, *)
    func testWhenHandleStrokeCompletionThenEventLogged() throws {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        defer { Container.shared.reset() }
        let workspaceView = PhotoEditingWorkspaceView()
        workspaceView.handleStrokeCompletion()

        let loggedEvent = try XCTUnwrap(logger.loggedEvents.first)
        XCTAssertEqual(loggedEvent.name, "PhotoEditingWorkspaceView.strokeCompleted")
        XCTAssertEqual(loggedEvent.info["tool"], "magic")
        XCTAssertEqual(loggedEvent.info["color"], "#000000")
    }
}
