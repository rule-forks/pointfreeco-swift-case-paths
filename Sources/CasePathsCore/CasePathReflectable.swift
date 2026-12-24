public protocol CasePathReflectable<Root> {
    associatedtype Root: CasePathable

    static func _case(for root: Root) -> PartialCaseKeyPath<Root>

    static var _allCaseKeyPaths: [PartialCaseKeyPath<Root>] { get }

    @available(*, deprecated, message: "Use 'root.case' instead")
    subscript(root: Root) -> PartialCaseKeyPath<Root> { get }
}

extension CasePathReflectable {
    @available(*, deprecated, message: "Use 'root.case' instead")
    public subscript(root: Root) -> PartialCaseKeyPath<Root> {
        root.case
    }
}

extension CasePathReflectable where Root.AllCasePaths == Self {
    @available(*, deprecated, message: "Implement 'static _case(for:)' instead")
    public static func _case(for root: Root) -> PartialCaseKeyPath<Root> {
        Root.allCasePaths[root]
    }
}

extension CasePathReflectable {
    @available(*, deprecated, message: "Implement 'static _allCaseKeyPaths' instead")
    public static var _allCaseKeyPaths: [PartialCaseKeyPath<Root>] {
        []
    }
}

extension CasePathReflectable
where Self: Swift.Sequence, Element == PartialCaseKeyPath<Root>, Root.AllCasePaths == Self {
    @available(*, deprecated, message: "Implement 'static _allCaseKeyPaths' instead")
    public static var _allCaseKeyPaths: [PartialCaseKeyPath<Root>] {
        Array(Root.allCasePaths)
    }
}

extension CasePathReflectable where Self: Swift.Sequence, Element == PartialCaseKeyPath<Root> {
    @available(*, deprecated, message: "Iterate over 'Array(Enum.allCasePaths)' instead")
    public func makeIterator() -> IndexingIterator<[PartialCaseKeyPath<Root>]> {
        Self._allCaseKeyPaths.makeIterator()
    }
}
