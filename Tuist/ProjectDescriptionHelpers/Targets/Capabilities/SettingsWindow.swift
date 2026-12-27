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
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "SettingsWindow",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(Defaults.doublesTarget),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
