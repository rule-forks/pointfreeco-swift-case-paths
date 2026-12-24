#if ThrowingModify
    // SAFETY: both properties are `let`s that no code reads after the error is made, except to print it.
    struct InvalidCase<Root, Value>: Swift.Error, @unchecked Sendable {
        let value: Root
        let keyPath: CaseKeyPath<Root, Value>
    }
#endif
