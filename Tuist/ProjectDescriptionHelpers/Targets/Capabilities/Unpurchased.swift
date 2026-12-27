import ProjectDescription

public enum Unpurchased {
    public static let target = Target.capabilitiesTarget(
        name: "Unpurchased",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(DesignSystem.target),
            .target(Logging.target),
            .target(Paywall.target, condition: .when([.macos])),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Unpurchased",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(Defaults.doublesTarget),
            .target(DesignSystem.target),
            .target(Logging.doublesTarget),
            .target(Paywall.doublesTarget, condition: .when([.macos])),
            .target(Paywall.target, condition: .when([.macos])),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
