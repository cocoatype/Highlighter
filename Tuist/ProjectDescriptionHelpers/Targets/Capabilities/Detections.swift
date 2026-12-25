import ProjectDescription

public enum Detections {
    public static let target = Target.capabilitiesTarget(
        name: "Detections",
        supportsNativeMac: true,
        dependencies: [
            .target(ErrorHandling.target),
            .target(Observations.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "Detections",
        supportsNativeMac: true,
        dependencies: [
            .target(Logging.doublesTarget),
            .target(Logging.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
