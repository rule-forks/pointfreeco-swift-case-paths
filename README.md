# pointfreeco-swift-case-paths

A fork of [pointfreeco/swift-case-paths](https://github.com/pointfreeco/swift-case-paths) 1.11.1: its API over rule.codes' packages. Not affiliated with pointfreeco.

The original is the work of pointfreeco, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Point-Free's [swift-case-paths](https://github.com/pointfreeco/swift-case-paths) 1.11.1, over rule.codes' [optic](https://github.com/rule-codes/optic).

Code that is written against Point-Free's library builds against this one when its manifest changes the lines below. The modules are still `CasePaths`, `CasePathsCore` and `CasePathsMacrosSupport`, and Point-Free's own tests pass against it, unchanged.

| Point-Free's name | What gives it here |
|---|---|
| `AnyCasePath`: its `embed` and `extract`, the identity path, a path chained with `\.first.second` | `Optic.Prism.Sendable` of rule.codes' [optic](https://github.com/rule-codes/optic), which the struct wraps: its `embed`, `extract`, `identity` and `appending` |
| `Case`, the value behind each case key path | The same prism, with `Any` as its source |
| `CasePathable`, `CasePathIterable`, `CasePathReflectable`, `CaseKeyPath`, `modify`, `is`, and the conformances of `Optional`, `Result` and `Never` | Point-Free's code: rule.codes' key paths lead to a prism and not to a case, so its `@Prisms` gives other types |
| The macro `@CasePathable` and `CasePathsMacrosSupport` | Point-Free's code, over [swift-syntax](https://github.com/swiftlang/swift-syntax) |
| The issue that `modify` reports when the case does not match | `reportIssue` of the fork [pointfreeco-swift-issue-reporting](https://github.com/rule-forks/pointfreeco-swift-issue-reporting) |
| `AnyCasePath(unsafe:)`, the prefix operator `/` and the other deprecated names, which find a case from its constructor | Point-Free's code: rule.codes does not read an enum's case from the runtime's metadata |

```swift
// Point-Free's package
.package(url: "https://github.com/pointfreeco/swift-case-paths", from: "1.11.1")
.product(name: "CasePaths", package: "swift-case-paths")

// This fork
.package(url: "https://github.com/rule-forks/pointfreeco-swift-case-paths", branch: "main")
.product(name: "CasePaths", package: "pointfreeco-swift-case-paths")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/pointfreeco/swift-case-paths`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/pointfreeco/swift-case-paths --mirror https://github.com/rule-forks/pointfreeco-swift-case-paths
swift package config set-mirror --original https://github.com/pointfreeco/swift-case-paths.git --mirror https://github.com/rule-forks/pointfreeco-swift-case-paths
```

The same holds for `https://github.com/pointfreeco/swift-issue-reporting`: this package stands on its fork, so a dependency that takes the original needs the mirror to `https://github.com/rule-forks/pointfreeco-swift-issue-reporting` too.

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 proved the dependency, product and mirror lines on 24 December 2026: with both mirrors it builds and runs, and without them SwiftPM refuses two packages with the same modules.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. The traits are Point-Free's: `CasePaths2Deprecations` and `ThrowingModify`, both off by default. Point-Free's own tests do not compile with `ThrowingModify`, in the original either.

No rule.codes package depends on this one.

## What differs from swift-case-paths

- added `CasePaths.EnumTypeDescriptor.==(_:_:)`: the original has the same operator, made by the compiler. This package builds with strict memory safety, which refuses the compiler's comparison of the raw pointer, so the operator is written out.

## Notice

The names, documentation and the code marked above as Point-Free's are Point-Free's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the upstream keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
