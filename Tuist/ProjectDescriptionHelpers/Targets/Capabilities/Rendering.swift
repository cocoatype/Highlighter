import ProjectDescription

public enum Rendering {
    public static let target = Target.capabilitiesTarget(
        name: "Rendering",
        supportsNativeMac: true,
        dependencies: [
            .target(Brushes.target),
            .target(DesignSystem.target),
            .target(ErrorHandling.target),
            .target(Geometry.target),
            .target(Redactions.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Rendering",
        supportsNativeMac: true,
        dependencies: [
            .target(Brushes.target),
            .target(DesignSystem.target),
            .target(Geometry.target),
            .target(Redactions.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )

    public static let doublesTarget = Target.capabilitiesDoublesTarget(
        name: "Rendering",
        supportsNativeMac: true,
        dependencies: [
            .target(Redactions.target),
        ]
    )
}
