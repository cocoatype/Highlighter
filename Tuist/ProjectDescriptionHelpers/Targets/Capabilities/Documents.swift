import ProjectDescription

/// The document model for the native AppKit app (#497). Its sources only
/// compile for native macOS; on other destinations the module is empty.
public enum Documents {
    public static let target = Target.capabilitiesTarget(
        name: "Documents",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(AppRatings.target),
            .target(Defaults.target),
            .target(DesignSystem.target),
            .target(Detections.target),
            .target(EditingEngine.target),
            .target(ErrorHandling.target),
            .target(Exporting.target),
            .target(Geometry.target),
            .target(Logging.target),
            .target(MainMenu.target),
            .target(Observations.target),
            .target(Redactions.target),
            .target(Rendering.target),
            .target(SeekUI.target),
            .target(Tools.target),
            .target(URLParsing.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Documents",
        supportsNativeMac: true,
        dependencies: [
            .target(Brushes.target),
            .target(Defaults.doublesTarget),
            .target(Defaults.target),
            .target(DesignSystem.target),
            .target(Detections.target),
            .target(EditingEngine.target),
            .target(Geometry.target),
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(MainMenu.target),
            .target(MainMenu.doublesTarget),
            .target(Observations.target),
            .target(Paywall.doublesTarget, condition: .when([.macos])),
            .target(Paywall.target, condition: .when([.macos])),
            .target(Purchasing.doublesTarget),
            .target(Purchasing.target),
            .target(Redactions.target),
            .target(Rendering.target),
            .target(SeekUI.target),
            .target(Tools.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
