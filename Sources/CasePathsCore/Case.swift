import Optic

@_documentation(visibility: internal)
@dynamicMemberLookup
public struct Case<Value>: Sendable {
    let prism: Optic<Any, Any, Value, Value>.Prism.Sendable
}

extension Case {
    public init<Root>(
        embed: @escaping @Sendable (Value) -> Root,
        extract: @escaping @Sendable (Root) -> Value?
    ) {
        self.init(
            prism: .init(
                embed: { embed($0) },
                extract: { ($0 as? Root).flatMap(extract) }
            )
        )
    }

    public init() {
        self.init(embed: { $0 }, extract: { $0 })
    }

    public init<Root>(_ keyPath: CaseKeyPath<Root, Value>) {
        self = Case<Root>()[keyPath: keyPath]
    }

    public subscript<AppendedValue>(
        dynamicMember keyPath: KeyPath<Value.AllCasePaths, AnyCasePath<Value, AppendedValue>>
    ) -> Case<AppendedValue>
    where Value: CasePathable {
        appending(Value.allCasePaths[keyPath: keyPath])
    }

    public func _embed(_ value: Value) -> Any {
        prism.embed(value)
    }

    public func _extract(from root: Any) -> Value? {
        prism.extract(root)
    }
}

extension Case {
    func appending<Next>(_ path: AnyCasePath<Value, Next>) -> Case<Next> {
        let prism = self.prism
        return Case<Next>(
            prism: .init(
                embed: { prism.embed(path.embed($0)) },
                extract: { prism.extract($0).flatMap { path.extract(from: $0) } }
            )
        )
    }

    func root<Root>(embedding value: Value) -> Root {
        guard let root = _embed(value) as? Root else {
            mismatched(Root.self)
        }
        return root
    }

    private func mismatched(_ root: Any.Type) -> Never {
        fatalError("The case path of a '\(Value.self)' does not embed in '\(root)'.")
    }
}
