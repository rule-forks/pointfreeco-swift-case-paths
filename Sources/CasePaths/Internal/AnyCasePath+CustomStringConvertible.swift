import IssueReporting

extension AnyCasePath {
    @available(
        iOS,
        deprecated: 9999,
        message: "Use 'CasePathable.modify', or 'extract' and 'embed', instead."
    )
    @available(
        macOS,
        deprecated: 9999,
        message: "Use 'CasePathable.modify', or 'extract' and 'embed', instead."
    )
    @available(
        tvOS,
        deprecated: 9999,
        message: "Use 'CasePathable.modify', or 'extract' and 'embed', instead."
    )
    @available(
        watchOS,
        deprecated: 9999,
        message: "Use 'CasePathable.modify', or 'extract' and 'embed', instead."
    )
    public func modify<Result>(
        _ root: inout Root,
        _ body: (inout Value) throws -> Result
    ) throws -> Result {
        guard var value = self.extract(from: root) else { throw ExtractionFailed() }
        let result = try body(&value)
        root = self.embed(value)
        return result
    }

    @available(iOS, deprecated: 9999, message: "Chain case key paths together, instead.")
    @available(macOS, deprecated: 9999, message: "Chain case key paths together, instead.")
    @available(tvOS, deprecated: 9999, message: "Chain case key paths together, instead.")
    @available(watchOS, deprecated: 9999, message: "Chain case key paths together, instead.")
    public func appending<AppendedValue>(
        path: AnyCasePath<Value, AppendedValue>
    ) -> AnyCasePath<Root, AppendedValue> {
        AnyCasePath<Root, AppendedValue>(
            embed: { self.embed(path.embed($0)) },
            extract: { self.extract(from: $0).flatMap(path.extract) }
        )
    }
}

extension AnyCasePath where Root == Value {
    @available(*, deprecated, message: "Use the '\\.self' case key path, instead")
    public static var `self`: Self {
        .init(
            embed: { $0 },
            extract: { .some($0) }
        )
    }
}

extension AnyCasePath where Root: _OptionalProtocol, Value == Root.Wrapped {
    @available(*, deprecated, message: "Use the '\\Optional.Cases.some' case key path, instead")
    public static var some: Self {
        .init(embed: { Root($0) }, extract: { $0.optional })
    }
}

extension AnyCasePath {
    @available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
    public init(_ embed: @escaping (Value) -> Root) {
        // SAFETY: an enum case's constructor holds no state.
        nonisolated(unsafe) let embed = embed
        self.init(unsafe: { unsafe embed($0) })
    }
}

extension AnyCasePath where Value == Void {
    @available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
    @_disfavoredOverload
    public init(_ root: @autoclosure @escaping @Sendable () -> Root) {
        self.init(unsafe: root())
    }
}

extension AnyCasePath where Root == Value {
    @available(*, deprecated, message: "Use the '\\.self' case key path, instead")
    public init(_ type: Root.Type) {
        self = .self
    }
}

prefix operator /

extension AnyCasePath {
    @_documentation(visibility: internal)
    @available(*, deprecated, message: "Use 'CasePathable.is' with a case key path, instead")
    public static func ~= (pattern: AnyCasePath, value: Root) -> Bool {
        pattern.extract(from: value) != nil
    }
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
public prefix func / <Root, Value>(
    embed: @escaping (Value) -> Root
) -> AnyCasePath<Root, Value> {
    // SAFETY: an enum case's constructor holds no state.
    nonisolated(unsafe) let embed = embed
    return AnyCasePath(
        embed: { unsafe embed($0) },
        extract: { extractHelp { unsafe embed($0) }($0) }
    )
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
public prefix func / <Root, Value>(
    embed: @escaping (Value) -> Root?
) -> AnyCasePath<Root?, Value> {
    // SAFETY: an enum case's constructor holds no state.
    nonisolated(unsafe) let embed = embed
    return AnyCasePath(
        embed: { unsafe embed($0) },
        extract: optionalPromotedExtractHelp { unsafe embed($0) }
    )
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
public prefix func / <Root>(
    root: @autoclosure @escaping @Sendable () -> Root
) -> AnyCasePath<Root, Void> {
    .init(embed: root, extract: extractVoidHelp(root()))
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
public prefix func / <Root>(
    root: @autoclosure @escaping @Sendable () -> Root?
) -> AnyCasePath<Root?, Void> {
    .init(embed: root, extract: optionalPromotedExtractVoidHelp(root()))
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Use the '\\.self' case key path, instead")
public prefix func / <Root>(
    type: Root.Type
) -> AnyCasePath<Root, Root> {
    .self
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Use a case key path (like '\\.self' or '\\.some'), instead")
public prefix func / <Root, Value>(
    path: AnyCasePath<Root, Value>
) -> AnyCasePath<Root, Value> {
    path
}

@_disfavoredOverload
@_documentation(visibility: internal)
@available(
    *,
    deprecated,
    message: "Use a 'CasePathable' case property via dynamic member lookup, instead"
)
public prefix func / <Root, Value>(
    embed: @escaping (Value) -> Root
) -> (Root) -> Value? {
    (/embed).extract(from:)
}

@_disfavoredOverload
@_documentation(visibility: internal)
@available(
    *,
    deprecated,
    message: "Use a 'CasePathable' case property via dynamic member lookup, instead"
)
public prefix func / <Root, Value>(
    embed: @escaping (Value) -> Root?
) -> (Root?) -> Value? {
    (/embed).extract(from:)
}

@_disfavoredOverload
@_documentation(visibility: internal)
@available(
    *,
    deprecated,
    message: "Use a 'CasePathable' case property via dynamic member lookup, instead"
)
public prefix func / <Root>(
    root: @autoclosure @escaping @Sendable () -> Root
) -> (Root) -> Void? {
    (/root).extract(from:)
}

@_disfavoredOverload
@_documentation(visibility: internal)
@available(
    *,
    deprecated,
    message: "Use a 'CasePathable' case property via dynamic member lookup, instead"
)
public prefix func / <Root>(
    root: @autoclosure @escaping @Sendable () -> Root
) -> (Root?) -> Void? {
    (/root).extract(from:)
}

precedencegroup CasePathCompositionPrecedence {
    associativity: left
}

infix operator .. : CasePathCompositionPrecedence

extension AnyCasePath {
    @_documentation(visibility: internal)
    @available(*, deprecated, message: "Append 'CasePathable' case key paths, instead")
    public static func .. <AppendedValue>(
        lhs: AnyCasePath,
        rhs: AnyCasePath<Value, AppendedValue>
    ) -> AnyCasePath<Root, AppendedValue> {
        lhs.appending(path: rhs)
    }

    @_documentation(visibility: internal)
    @available(*, deprecated, message: "Append 'CasePathable' case key paths, instead")
    public static func .. <AppendedValue>(
        lhs: AnyCasePath,
        rhs: @escaping (AppendedValue) -> Value
    ) -> AnyCasePath<Root, AppendedValue> {
        lhs.appending(path: /rhs)
    }
}

@_documentation(visibility: internal)
@available(*, deprecated, message: "Chain 'CasePathable' case properties, instead")
public func .. <Root, Value, AppendedValue>(
    lhs: @escaping (Root) -> Value?,
    rhs: @escaping (AppendedValue) -> Value
) -> (Root) -> AppendedValue? {
    return { root in lhs(root).flatMap((/rhs).extract(from:)) }
}

@available(
    *,
    deprecated,
    message: "Use XCTest's 'XCTUnwrap' with a 'CasePathable' case property, instead"
)
public func XCTUnwrap<Enum, Case>(
    _ enum: @autoclosure () throws -> Enum,
    case extract: (Enum) -> Case?,
    _ message: @autoclosure () -> String = "",
    file: StaticString = #filePath,
    line: UInt = #line
) throws -> Case {
    let `enum` = try `enum`()
    guard let value = extract(`enum`)
    else {
        let message = message()
        reportIssue(
            """
            XCTUnwrap: Expected to extract value of type "\(typeName(Case.self))" from \
            "\(typeName(Enum.self))"\
            \(message.isEmpty ? "" : " - " + message) …

              Actual:
                \(String(describing: `enum`))
            """,
            filePath: file,
            line: line
        )
        throw UnwrappingCase()
    }
    return value
}

@available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
public func XCTModify<Enum, Case>(
    _ enum: inout Enum,
    case casePath: AnyCasePath<Enum, Case>,
    _ message: @autoclosure () -> String = "",
    _ body: (inout Case) throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    _XCTModify(&`enum`, case: casePath, message(), mutate: body, file: file, line: line)
}

@available(*, deprecated, message: "Use 'CustomDebugStringConvertible.debugDescription', instead")
extension AnyCasePath: CustomStringConvertible {
    public var description: String {
        "AnyCasePath<\(typeName(Root.self)), \(typeName(Value.self))>"
    }
}

extension AnyCasePath where Root == Void {
    @available(*, deprecated)
    public static func constant(_ value: @autoclosure @escaping @Sendable () -> Value) -> Self {
        .init(
            embed: { _ in () },
            extract: { .some(value()) }
        )
    }
}

extension AnyCasePath where Value == Never {
    @available(*, deprecated)
    public static var never: Self {
        @Sendable func absurd<A>(_ never: Never) -> A {}
        return .init(
            embed: absurd,
            extract: { _ in nil }
        )
    }
}

extension AnyCasePath where Value: RawRepresentable, Root == Value.RawValue {
    @available(*, deprecated)
    public static var rawValue: Self {
        .init(
            embed: { $0.rawValue },
            extract: { Value(rawValue: $0) }
        )
    }
}

extension AnyCasePath where Value: LosslessStringConvertible, Root == String {
    @available(*, deprecated)
    public static var description: Self {
        .init(
            embed: { $0.description },
            extract: { Value($0) }
        )
    }
}

extension AnyCasePath {
    @available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
    public static func `case`(_ embed: @escaping @Sendable (Value) -> Root) -> Self {
        self.init(
            embed: embed,
            extract: { CasePaths.extract(embed)($0) }
        )
    }
}

extension AnyCasePath where Value == Void {
    @available(*, deprecated, message: "Use a 'CasePathable' case key path, instead")
    public static func `case`(_ value: @autoclosure @escaping @Sendable () -> Root) -> Self {
        Self(
            embed: value,
            extract: extractVoidHelp(value())
        )
    }
}

@available(*, deprecated, message: "Use a '@CasePathable' case property, instead")
public func extract<Root, Value>(
    case embed: @escaping @Sendable (Value) -> Root,
    from root: Root
) -> Value? {
    CasePaths.extract(embed)(root)
}

@available(*, deprecated, message: "Use a '@CasePathable' case property, instead")
public func extract<Root, Value>(
    case embed: @escaping @Sendable (Value) -> Root?,
    from root: Root?
) -> Value? {
    CasePaths.extract(embed)(root)
}

@available(*, deprecated, message: "Use a '@CasePathable' case property, instead")
public func extract<Root, Value>(_ embed: @escaping @Sendable (Value) -> Root) -> (Root) -> Value? {
    extractHelp(embed)
}

@available(*, deprecated, message: "Use a '@CasePathable' case property, instead")
public func extract<Root, Value>(
    _ embed: @escaping @Sendable (Value) -> Root?
) -> @Sendable (Root?) -> Value? {
    optionalPromotedExtractHelp(embed)
}
