import ProjectDescription

public enum AppRatings {
    public static let target = Target.capabilitiesTarget(
        name: "AppRatings",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(ErrorHandling.target),
            .target(Logging.target),
            .target(Paywall.target),
            .target(Purchasing.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "AppRatings",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .target(Defaults.doublesTarget),
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .target(Paywall.doublesTarget, condition: .when([.macos])),
            .target(Paywall.target, condition: .when([.macos])),
            .target(Purchasing.doublesTarget),
            .target(Purchasing.target),
            .target(TestHelpers.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
