extension AnyCasePath {
    @available(iOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @available(macOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @available(tvOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @available(watchOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    public init(unsafe embed: @escaping @Sendable (Value) -> Root) {
        func open<O: _OptionalProtocol>(_: O.Type) -> @Sendable (Root) -> Value? {
            let extract = unsafe optionalPromotedExtractHelp(
                unsafeBitCast(embed, to: (@Sendable (Value) -> O.Wrapped?).self)
            )
            return { root in extract((root as? O)?.optional) }
        }
        let extract =
            (Root.self as? any _OptionalProtocol.Type).map { open($0) }
            ?? extractHelp(embed)
        self.init(embed: embed, extract: extract)
    }

    @available(iOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @available(macOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @available(tvOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @available(watchOS, deprecated: 9999, message: "Use a 'CasePathable' case key path, instead")
    @_disfavoredOverload
    public init(unsafe root: @autoclosure @escaping @Sendable () -> Root) where Value == Void {
        func open<O: _OptionalProtocol>(_: O.Type) -> @Sendable (Root) -> Void? {
            let extract = optionalPromotedExtractVoidHelp((root() as? O)?.optional)
            return { root in extract((root as? O)?.optional) }
        }
        let extract =
            (Root.self as? any _OptionalProtocol.Type).map { open($0) }
            ?? extractVoidHelp(root())
        self.init(embed: root, extract: extract)
    }
}
