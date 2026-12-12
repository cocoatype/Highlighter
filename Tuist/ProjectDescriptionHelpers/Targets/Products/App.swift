//
//  App.swift
//  HighlighterManifests
//
//  Created by Geoff Pado on 3/15/24.
//

import ProjectDescription

public enum App {
    public static let target = Target.target(
        name: "Highlighter",
        destinations: [.iPhone, .iPad, .macCatalyst, .appleVisionWithiPadDesign],
        product: .app,
        bundleId: "com.cocoatype.Highlighter",
        infoPlist: "App/Info.plist",
        buildableFolders: [
            .folder("App/Sources"),
            .folder("App/Resources"),
        ],
        entitlements: "App/Highlighter.entitlements",
        dependencies: [
            .target(Action.target, condition: .when([.ios])),
            .target(Core.target),
            .target(Photo.target, condition: .when([.ios])),
            .target(Shortcuts.target),
            .target(Widgets.target, condition: .when([.ios])),
        ],
        settings: .settings(
            base: [
                "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "Accent Color",
                "DERIVE_MACCATALYST_PRODUCT_BUNDLE_IDENTIFIER": "NO",
                "TARGETED_DEVICE_FAMILY": "1,2,6",
                "COCOATYPE_APPEARANCE": "Dark",
                "COCOATYPE_APPEARANCE[sdk=macosx*]": "Automatic",
                "SWIFT_APPROACHABLE_CONCURRENCY": true,
                "SWIFT_UPCOMING_FEATURE_EXISTENTIAL_ANY": true,
            ],
            debug: [
                // Overrides the recommended ad hoc identity for Catalyst, so
                // the app keeps its entitlements in Debug.
                "CODE_SIGN_IDENTITY[sdk=macosx*]": "Apple Development",
                "ENABLE_DEBUG_DYLIB": false,
            ], release: [
                "CODE_SIGN_IDENTITY[sdk=macosx*]": .string(Shared.releaseCodeSignIdentity),
                "PROVISIONING_PROFILE_SPECIFIER": "Black Highlighter (iOS App)",
                "PROVISIONING_PROFILE_SPECIFIER[sdk=macosx*]": "Black Highlighter (macOS App)",
            ],
            defaultSettings: .recommended(excluding: [
                "CODE_SIGN_IDENTITY",
            ])
        )
    )
}
