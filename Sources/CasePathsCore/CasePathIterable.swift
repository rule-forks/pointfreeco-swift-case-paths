public protocol CasePathIterable: CasePathable
where AllCasePaths: Swift.Sequence, AllCasePaths.Element == PartialCaseKeyPath<Self> {}
