import Optic

@dynamicMemberLookup
public struct AnyCasePath<Root, Value>: Sendable {
    let prism: Optic<Root, Root, Value, Value>.Prism.Sendable

    init(prism: Optic<Root, Root, Value, Value>.Prism.Sendable) {
        self.prism = prism
    }

    public init(
        embed: @escaping @Sendable (Value) -> Root,
        extract: @escaping @Sendable (Root) -> Value?
    ) {
        self.init(prism: .init(embed: { embed($0) }, extract: { extract($0) }))
    }
}

extension AnyCasePath where Root == Value {
    public init() where Root == Value {
        self.init(prism: .identity)
    }
}

extension AnyCasePath: CustomDebugStringConvertible {
    public var debugDescription: String {
        "AnyCasePath<\(typeName(Root.self)), \(typeName(Value.self))>"
    }
}

extension AnyCasePath {

    public static func _$embed(
        _ embed: @escaping (Value) -> Root,
        extract: @escaping @Sendable (Root) -> Value?
    ) -> Self {
        // SAFETY: the macro passes a case constructor or a closure that captures nothing, and neither holds state.
        nonisolated(unsafe) let embed = embed
        return Self(embed: { unsafe embed($0) }, extract: extract)
    }

    public func embed(_ value: Value) -> Root {
        prism.embed(value)
    }

    public func extract(from root: Root) -> Value? {
        prism.extract(root)
    }
}
