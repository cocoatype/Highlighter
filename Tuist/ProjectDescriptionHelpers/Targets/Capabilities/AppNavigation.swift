import ProjectDescription

public enum AppNavigation {
    public static let target = Target.capabilitiesTarget(
        name: "AppNavigation",
        supportsNativeMac: true,
        dependencies: [
            .target(AlbumsData.target),
            .target(Redactions.target),
        ]
    )

    public static let doublesTarget = Target.capabilitiesDoublesTarget(
        name: "AppNavigation",
        supportsNativeMac: true
    )
}
