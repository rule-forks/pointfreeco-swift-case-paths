public typealias _SendableKeyPath<Root, Value> = any Sendable & KeyPath<Root, Value>

extension _AppendKeyPath {
    @_transparent
    package func unsafeSendable<Root, Value>() -> _SendableKeyPath<Root, Value>
    where Self == KeyPath<Root, Value> {
        unsafe unsafeBitCast(self, to: _SendableKeyPath<Root, Value>.self)
    }
}
