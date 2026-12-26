import ProjectDescription

public enum Exporting {
    public static let target = Target.capabilitiesTarget(
        name: "Exporting",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(ErrorHandling.target),
            .target(Geometry.target),
            .target(Logging.target),
            .target(Redactions.target),
            .target(Rendering.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Exporting",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(Defaults.doublesTarget),
            .target(DesignSystem.target),
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(Redactions.target),
            .target(Rendering.doublesTarget),
            .target(Rendering.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
