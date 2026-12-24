extension Never: CasePathable, CasePathIterable {
    public struct AllCasePaths: CasePathReflectable, Sendable {}

    public static var allCasePaths: AllCasePaths {
        AllCasePaths()
    }
}

extension Never.AllCasePaths {
    public static func _case(for root: Never) -> PartialCaseKeyPath<Never> {
        \.never
    }

    public static var _allCaseKeyPaths: [PartialCaseKeyPath<Never>] {
        []
    }
}

extension Case where Value: CasePathable {
    public var never: Case<Never> {
        @Sendable func absurd<T>(_: Never) -> T {}
        return Case<Never>(embed: absurd, extract: { (_: Value) in nil })
    }
}

extension Case {
    @available(*, deprecated, message: "This enum must be '@CasePathable' to enable key path syntax")
    public var never: Case<Never> {
        @Sendable func absurd<T>(_: Never) -> T {}
        return Case<Never>(embed: absurd, extract: { (_: Value) in nil })
    }
}

extension Never.AllCasePaths: Swift.Sequence {
    @available(*, deprecated, message: "Iterate over 'Array(Never.allCasePaths)' instead")
    public func makeIterator() -> IndexingIterator<[PartialCaseKeyPath<Never>]> {
        Self._allCaseKeyPaths.makeIterator()
    }
}
