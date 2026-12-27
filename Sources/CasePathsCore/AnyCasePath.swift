@dynamicMemberLookup
public struct AnyCasePath<Root, Value>: Sendable {
    private let _embed: @Sendable (Value) -> Root
    private let _extract: @Sendable (Root) -> Value?

    public init(
        embed: @escaping @Sendable (Value) -> Root,
        extract: @escaping @Sendable (Root) -> Value?
    ) {
        self._embed = embed
        self._extract = extract
    }
}

extension AnyCasePath where Root == Value {
    public init() where Root == Value {
        self.init(embed: { $0 }, extract: { $0 })
    }
}

extension AnyCasePath: CustomDebugStringConvertible {
    public var debugDescription: String {
        "AnyCasePath<\(typeName(Root.self)), \(typeName(Value.self))>"
    }
}

extension AnyCasePath {
    func appending<Next>(_ path: AnyCasePath<Value, Next>) -> AnyCasePath<Root, Next> {
        AnyCasePath<Root, Next>(
            embed: { self.embed(path.embed($0)) },
            extract: { self.extract(from: $0).flatMap { path.extract(from: $0) } }
        )
    }

    public static func _$embed(
        _ embed: @escaping (Value) -> Root,
        extract: @escaping @Sendable (Root) -> Value?
    ) -> Self {
        // SAFETY: the macro passes a case constructor or a closure that captures nothing, and neither holds state.
        nonisolated(unsafe) let embed = embed
        return Self(embed: { unsafe embed($0) }, extract: extract)
    }

    public func embed(_ value: Value) -> Root {
        _embed(value)
    }

    public func extract(from root: Root) -> Value? {
        _extract(root)
    }
}
