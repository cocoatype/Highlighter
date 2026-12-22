import ProjectDescription

public enum EditingEngine {
    public static let target = Target.capabilitiesTarget(
        name: "EditingEngine",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(DesignSystem.target),
            .target(Geometry.target),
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
            .target(Geometry.target),
            .target(Observations.target),
            .target(Redactions.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
