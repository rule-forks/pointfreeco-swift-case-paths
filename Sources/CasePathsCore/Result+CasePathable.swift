extension Result: CasePathable, CasePathIterable {
    public struct AllCasePaths: CasePathReflectable, Sendable {}

    public static var allCasePaths: AllCasePaths {
        AllCasePaths()
    }
}

extension Result.AllCasePaths {
    public static func _case(for root: Result) -> PartialCaseKeyPath<Result> {
        switch root {
        case .success: return \.success
        case .failure: return \.failure
        }
    }

    public static var _allCaseKeyPaths: [PartialCaseKeyPath<Result>] {
        [\.success, \.failure]
    }

    public var success: AnyCasePath<Result, Success> {
        AnyCasePath(
            embed: { .success($0) },
            extract: {
                guard case .success(let value) = $0 else { return nil }
                return value
            }
        )
    }

    public var failure: AnyCasePath<Result, Failure> {
        AnyCasePath(
            embed: { .failure($0) },
            extract: {
                guard case .failure(let value) = $0 else { return nil }
                return value
            }
        )
    }
}

extension Result.AllCasePaths: Swift.Sequence {
    @available(*, deprecated, message: "Iterate over 'Array(Result.allCasePaths)' instead")
    public func makeIterator() -> IndexingIterator<[PartialCaseKeyPath<Result>]> {
        Self._allCaseKeyPaths.makeIterator()
    }
}
