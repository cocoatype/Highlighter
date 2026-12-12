import ProjectDescription

public enum Shared {
    static let resources: [ResourceFileElement] = [
        "App/Resources/Assets.xcassets",
        "App/Resources/AppIcon.icon",
    ]

    public static let releaseCodeSignIdentity = "Apple Distribution"

    public static let settings: Settings = .settings(base: [
        "CURRENT_PROJECT_VERSION": "0",
        "DERIVE_MACCATALYST_PRODUCT_BUNDLE_IDENTIFIER": "NO",
        "DEVELOPMENT_TEAM": "287EDDET2B",
        "ENABLE_HARDENED_RUNTIME[sdk=macosx*]": "YES",
        "IPHONEOS_DEPLOYMENT_TARGET": "15.0",
        "MACOSX_DEPLOYMENT_TARGET": "13.0",
        "MARKETING_VERSION": "999",
        "OTHER_CODE_SIGN_FLAGS": "--deep",
        "SWIFT_VERSION": "6.0",
        "TARGETED_DEVICE_FAMILY": "1,2,6",
    ], debug: [
        // Debug builds sign automatically with any development certificate
        // on the team, so they build on any Mac signed in to the account.
        "CODE_SIGN_IDENTITY": "Apple Development",
        "CODE_SIGN_STYLE": "Automatic",
    ], release: [
        "CODE_SIGN_IDENTITY": .string(Shared.releaseCodeSignIdentity),
        "CODE_SIGN_STYLE": "Manual",
    ])
}
