// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "pointfreeco-swift-case-paths",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "CasePaths", targets: ["CasePaths"]),
        .library(name: "CasePathsCore", targets: ["CasePathsCore"]),
        .library(name: "CasePathsMacrosSupport", targets: ["CasePathsMacrosSupport"]),
    ],
    traits: [
        .trait(
            name: "CasePaths2Deprecations",
            description: """
                Hard-deprecates APIs that will be changed or removed in CasePaths 2.0.
                """
        ),
        .trait(
            name: "ThrowingModify",
            description: """
                Makes 'CasePathable.modify' throw an error when the case does not match, which will be the \
                default behavior in CasePaths 2.0.
                """
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-issue-reporting", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-macro-testing", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
    ],
    targets: [
        .target(
            name: "CasePaths",
            dependencies: [
                .target(name: "CasePathsCore"),
                .target(name: "CasePathsMacros"),
                .product(name: "IssueReporting", package: "pointfreeco-swift-issue-reporting"),
            ]
        ),
        .target(
            name: "CasePathsCore",
            dependencies: [
                .product(name: "IssueReporting", package: "pointfreeco-swift-issue-reporting"),
                .product(name: "Optic", package: "optic"),
            ]
        ),
        .target(
            name: "CasePathsMacrosSupport",
            dependencies: [
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .macro(
            name: "CasePathsMacros",
            dependencies: [
                .target(name: "CasePathsMacrosSupport"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "CasePathsTests",
            dependencies: [
                .target(name: "CasePaths"),
                .target(name: "CasePathsMacrosSupport"),
            ]
        ),
        .testTarget(
            name: "CasePathsMacrosTests",
            dependencies: [
                .target(name: "CasePathsMacros"),
                .target(name: "CasePathsMacrosSupport"),
                .product(name: "MacroTesting", package: "pointfreeco-swift-macro-testing"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
