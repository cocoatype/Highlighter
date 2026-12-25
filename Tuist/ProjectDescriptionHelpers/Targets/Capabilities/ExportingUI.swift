import ProjectDescription

public enum ExportingUI {
    public static let target = Target.capabilitiesTarget(
        name: "ExportingUI",
        hasResources: true,
        dependencies: [
            .target(Defaults.target),
            .target(DesignSystem.target),
            .target(ErrorHandling.target),
            .target(Exporting.target),
            .target(Redactions.target),
            .target(Rendering.target),
            .external(name: "FactoryKit"),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "ExportingUI",
        dependencies: [
            .target(Defaults.target),
            .target(Defaults.doublesTarget),
            .target(Exporting.target),
            .target(Rendering.doublesTarget),
            .target(Rendering.target),
            .external(name: "FactoryKit"),
            .external(name: "FactoryTesting"),
        ]
    )
}
