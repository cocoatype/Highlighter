import ProjectDescription
import ProjectDescriptionHelpers

let testTargets: [Target] = [
    AlbumsData.testTarget,
    AlbumsUI.testTarget,
    AppRatings.testTarget,
    Brushes.testTarget,
    Core.testTarget,
    Defaults.testTarget,
    DesignSystem.testTarget,
    DesktopSettingsUI.testTarget,
    Detections.testTarget,
    DocumentScanning.testTarget,
    Documents.testTarget,
    Editing.testTarget,
    EditingEngine.testTarget,
    EditingToolbar.testTarget,
    ErrorHandling.testTarget,
    Exporting.testTarget,
    ExportingUI.testTarget,
    FeatureFlagging.testTarget,
    Geometry.testTarget,
    ImageOpening.testTarget,
    IntroView.testTarget,
    Logging.testTarget,
    MainMenu.testTarget,
    MobileAutoRedactionsUI.testTarget,
    MobileSettingsUI.testTarget,
    Observations.testTarget,
    Paywall.testTarget,
    PhotoLibrary.testTarget,
    PhotoPermissions.testTarget,
    PhotoPicker.testTarget,
    Purchasing.testTarget,
    Redactions.testTarget,
    Rendering.testTarget,
    SeekUI.testTarget,
    SettingsWindow.testTarget,
    Shortcuts.testTarget,
    Tools.testTarget,
    Unpurchased.testTarget,
    URLParsing.testTarget,
    UserActivities.testTarget,
]

// Test targets that also build for native macOS. These run in the NativeMacTests scheme, so a module is tested on
// native macOS as soon as its test target passes `supportsNativeMac: true`.
let nativeMacTestTargets = testTargets.filter { $0.destinations.contains(.mac) }

let project = Project(
    name: "Highlighter",
    organizationName: "Cocoatype, LLC",
    settings: Shared.settings,
    targets: [
        // products
        App.target,
        MacApp.target,
        Action.target,
        Photo.target,
        Widgets.target,
        // modules
        AlbumsData.target,
        AlbumsUI.target,
        AppNavigation.target,
        AppRatings.target,
        BarBuilder.target,
        Brushes.target,
        Core.target,
        DebugOverlay.target,
        Defaults.target,
        DesignSystem.target,
        DesktopAutoRedactionsUI.target,
        DesktopSettingsUI.target,
        Detections.target,
        DocumentScanning.target,
        Documents.target,
        Editing.target,
        EditingEngine.target,
        EditingToolbar.target,
        ErrorHandling.target,
        Exporting.target,
        ExportingUI.target,
        FeatureFlagging.target,
        Geometry.target,
        ImageOpening.target,
        IntroView.target,
        Logging.target,
        MainMenu.target,
        MobileAutoRedactionsUI.target,
        MobileSettingsUI.target,
        Observations.target,
        Paywall.target,
        PhotoLibrary.target,
        PhotoPermissions.target,
        PhotoPicker.target,
        Purchasing.target,
        Redactions.target,
        Rendering.target,
        Scenes.target,
        SeekUI.target,
        SettingsWindow.target,
        Shortcuts.target,
        Tools.target,
        Unpurchased.target,
        URLParsing.target,
        UserActivities.target,
        // doubles
        AppNavigation.doublesTarget,
        Defaults.doublesTarget,
        DesignSystem.doublesTarget,
        EditingEngine.doublesTarget,
        Logging.doublesTarget,
        MainMenu.doublesTarget,
        Paywall.doublesTarget,
        Purchasing.doublesTarget,
        Rendering.doublesTarget,
        // test helpers
        TestHelpers.target,
        TestHelpers.interfaceTarget,
    ] + testTargets,
    schemes: [
        .scheme(
            name: "Highlighter",
            buildAction: .buildAction(targets: [
                .target(App.target.name),
            ]),
            testAction: .testPlans([
                "Highlighter.xctestplan",
            ]),
            runAction: .runAction(
                arguments: .arguments(
                    environmentVariables: [
                        "OVERRIDE_PURCHASE": .environmentVariable(value: "", isEnabled: false),
                        "SHOW_DEBUG_OVERLAY": .environmentVariable(value: "", isEnabled: false),
                    ],
                    launchArguments: [
                    ]
                ),
                options: .options(
                    storeKitConfigurationPath: "App/Configuration.storekit"
                )
            )
        ),
        .scheme(
            name: "NativeMacTests",
            testAction: .targets(
                nativeMacTestTargets.map { "\($0.name)" },
                arguments: .arguments(
                    environmentVariables: [
                        "IS_TEST": .environmentVariable(value: "1", isEnabled: true),
                    ],
                    launchArguments: [
                        .launchArgument(name: "-FeatureFlag.autoRedactInEdit YES", isEnabled: true),
                    ]
                )
            )
        ),
    ]
)
