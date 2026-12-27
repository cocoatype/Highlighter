import ProjectDescription

/// The Settings window for the native AppKit app (#487). Its sources only
/// compile for native macOS; on other destinations the module is empty.
public enum SettingsWindow {
    public static let target = Target.capabilitiesTarget(
        name: "SettingsWindow",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(Paywall.target),
            .target(Purchasing.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "SettingsWindow",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(Defaults.doublesTarget),
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(Paywall.target),
            .target(Purchasing.doublesTarget),
            .target(Purchasing.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
