import ProjectDescription

public enum Logging {
    public static let target = Target.capabilitiesTarget(
        name: "Logging",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.target),
            .external(name: "FactoryKit"),
            .external(name: "TelemetryClient"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Logging",
        supportsNativeMac: true,
        dependencies: [
            .target(Defaults.doublesTarget),
            .target(Defaults.target),
            .target(doublesTarget),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
            .external(name: "TelemetryClient"),
        ]
    )

    public static let doublesTarget = Target.capabilitiesDoublesTarget(
        name: "Logging",
        supportsNativeMac: true,
        dependencies: [
            .target(TestHelpers.interfaceTarget),
        ],
    )
}
