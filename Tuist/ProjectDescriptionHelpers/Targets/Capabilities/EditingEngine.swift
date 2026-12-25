import ProjectDescription

public enum EditingEngine {
    public static let target = Target.capabilitiesTarget(
        name: "EditingEngine",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(DesignSystem.target),
            .target(Detections.target),
            .target(ErrorHandling.target),
            .target(Geometry.target),
            .target(Logging.target),
            .target(Observations.target),
            .target(Redactions.target),
            .target(Tools.target),
            .target(UserActivities.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "EditingEngine",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.doublesTarget),
            .target(Defaults.target),
            .target(DesignSystem.target),
            .target(Detections.target),
            .target(doublesTarget),
            .target(Geometry.target),
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(Observations.target),
            .target(Redactions.target),
            .target(Tools.target),
            .target(UserActivities.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )

    public static let doublesTarget = Target.capabilitiesDoublesTarget(
        name: "EditingEngine",
        supportsNativeMac: true,
        dependencies: [
            .target(Observations.target),
        ]
    )
}
