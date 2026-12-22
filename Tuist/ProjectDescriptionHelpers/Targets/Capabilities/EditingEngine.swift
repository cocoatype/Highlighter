import ProjectDescription

public enum EditingEngine {
    public static let target = Target.capabilitiesTarget(
        name: "EditingEngine",
        supportsNativeMac: true,
        dependencies: [
            .target(DesignSystem.target),
            .target(Geometry.target),
            .target(Logging.target),
            .target(Observations.target),
            .target(Redactions.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "EditingEngine",
        supportsNativeMac: true,
        dependencies: [
            .target(DesignSystem.target),
            .target(doublesTarget),
            .target(Geometry.target),
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(Observations.target),
            .target(Redactions.target),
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
