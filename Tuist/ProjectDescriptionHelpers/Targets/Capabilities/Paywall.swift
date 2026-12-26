import ProjectDescription

public enum Paywall {
    public static let target = Target.capabilitiesTarget(
        name: "Paywall",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(DesignSystem.target),
            .target(ErrorHandling.target),
            .target(Logging.target),
            .target(Purchasing.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Paywall",
        supportsNativeMac: true,
        dependencies: [
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(Purchasing.doublesTarget),
            .target(Purchasing.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )

    public static let doublesTarget = Target.capabilitiesDoublesTarget(
        name: "Paywall",
        supportsNativeMac: true
    )
}
