import ProjectDescription

public enum UserActivities {
    public static let target = Target.capabilitiesTarget(
        name: "UserActivities",
        hasResources: true,
        supportsNativeMac: true,
        dependencies: [
            .target(AlbumsData.target),
            .target(Redactions.target),
        ]
    )

    public static let testTarget = Target.capabilitiesTestTarget(
        name: "UserActivities",
        supportsNativeMac: true,
        dependencies: [
            .target(DesignSystem.target),
            .target(Redactions.target),
        ]
    )
}
