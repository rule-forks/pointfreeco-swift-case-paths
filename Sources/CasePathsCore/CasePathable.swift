import IssueReporting
import Optic

public protocol CasePathable {
    associatedtype AllCasePaths

    static var allCasePaths: AllCasePaths { get }

    var `case`: PartialCaseKeyPath<Self> { get }

    static var _allCaseKeyPaths: [PartialCaseKeyPath<Self>] { get }
}

public typealias CaseKeyPath<Root, Value> = KeyPath<Case<Root>, Case<Value>>

extension CaseKeyPath {
    public func callAsFunction<Enum, AssociatedValue>(_ value: AssociatedValue) -> Enum
    where Root == Case<Enum>, Value == Case<AssociatedValue> {
        Case(self).root(embedding: value)
    }

    public func callAsFunction<Enum>() -> Enum
    where Root == Case<Enum>, Value == Case<Void> {
        Case(self).root(embedding: ())
    }

    public static func ~= <Enum: CasePathable, AssociatedValue>(lhs: KeyPath, rhs: Enum) -> Bool
    where Root == Case<Enum>, Value == Case<AssociatedValue> {
        rhs[case: lhs] != nil
    }
}

public typealias PartialCaseKeyPath<Root> = PartialKeyPath<Case<Root>>

extension _AppendKeyPath {
    @_disfavoredOverload
    public func callAsFunction<Enum: CasePathable>(
        _ value: Any
    ) -> Enum?
    where Self == PartialCaseKeyPath<Enum> {
        func open<AnyAssociatedValue>(_ value: AnyAssociatedValue) -> Enum? {
            (Case<Enum>()[keyPath: self] as? Case<AnyAssociatedValue>)?._embed(value) as? Enum
                ?? (Case<Enum>()[keyPath: self] as? Case<AnyAssociatedValue?>)?._embed(value) as? Enum
        }
        return _openExistential(value, do: open)
    }
}

extension CasePathable {
    public typealias Cases = Case<Self>

    public subscript<Value>(case keyPath: CaseKeyPath<Self, Value>) -> Value? {
        Case(keyPath)._extract(from: self)
    }

    @_disfavoredOverload
    public subscript(case keyPath: PartialCaseKeyPath<Self>) -> Any? {
        (Case<Self>()[keyPath: keyPath] as? any _AnyCase)?.extractAny(from: self)
    }

    @_disfavoredOverload
    public subscript<Value>(case keyPath: CaseKeyPath<Self, Value>) -> Value {
        @available(*, unavailable)
        get { fatalError("The value of a case can be set, not read, without an optional.") }
        set {
            let `case` = Case(keyPath)
            guard `case`._extract(from: self) != nil else { return }
            self = `case`.root(embedding: newValue)
        }
    }

    public subscript<Value>(
        dynamicMember keyPath: KeyPath<Self.AllCasePaths, AnyCasePath<Self, Value>>
    ) -> Value? {
        get { Self.allCasePaths[keyPath: keyPath].extract(from: self) }
        @available(*, unavailable, message: "Write 'enum = .case(value)', not 'enum.case = value'")
        set {
            let casePath = Self.allCasePaths[keyPath: keyPath]
            guard casePath.extract(from: self) != nil else {
                return
            }
            if let newValue {
                self = casePath.embed(newValue)
            }
        }
    }

    @_disfavoredOverload
    public subscript<Value>(
        dynamicMember keyPath: KeyPath<Self.AllCasePaths, AnyCasePath<Self, Value>>
    ) -> Value {
        @available(*, unavailable)
        get {
            guard let value = Self.allCasePaths[keyPath: keyPath].extract(from: self) else {
                fatalError("The enum holds another case.")
            }
            return value
        }
        set {
            let casePath = Self.allCasePaths[keyPath: keyPath]
            guard casePath.extract(from: self) != nil else {
                return
            }
            self = casePath.embed(newValue)
        }
    }

    public func `is`(_ keyPath: PartialCaseKeyPath<Self>) -> Bool {
        self[case: keyPath] != nil
    }

    #if ThrowingModify
        public mutating func modify<Value, R>(
            _ keyPath: CaseKeyPath<Self, Value>,
            _ body: (inout Value) throws -> R,
            fileID: StaticString = #fileID,
            filePath: StaticString = #filePath,
            line: UInt = #line,
            column: UInt = #column
        ) throws -> R {
            let `case` = Case(keyPath)
            guard var value = `case`._extract(from: self) else {
                throw InvalidCase(value: self, keyPath: keyPath)
            }
            let result = try body(&value)
            self = `case`.root(embedding: value)
            return result
        }
    #else
        #if CasePaths2Deprecations
            @available(*, deprecated, message: "'modify' will throw an error when the case does not match in CasePaths 2.0; enable the 'ThrowingModify' package trait to migrate")
        #else
            @available(iOS, deprecated: 9999, message: "'modify' will throw an error when the case does not match in CasePaths 2.0; enable the 'ThrowingModify' package trait to migrate")
            @available(macOS, deprecated: 9999, message: "'modify' will throw an error when the case does not match in CasePaths 2.0; enable the 'ThrowingModify' package trait to migrate")
            @available(tvOS, deprecated: 9999, message: "'modify' will throw an error when the case does not match in CasePaths 2.0; enable the 'ThrowingModify' package trait to migrate")
            @available(watchOS, deprecated: 9999, message: "'modify' will throw an error when the case does not match in CasePaths 2.0; enable the 'ThrowingModify' package trait to migrate")
        #endif
        public mutating func modify<Value>(
            _ keyPath: CaseKeyPath<Self, Value>,
            yield: (inout Value) -> Void,
            fileID: StaticString = #fileID,
            filePath: StaticString = #filePath,
            line: UInt = #line,
            column: UInt = #column
        ) {
            let `case` = Case(keyPath)
            guard var value = `case`._extract(from: self) else {
                reportIssue(
                    """
                    Can't modify '\(String(describing: self))' via 'CaseKeyPath<\(Self.self), \(Value.self)>' \
                    (aka '\(String(reflecting: keyPath))')
                    """,
                    fileID: fileID,
                    filePath: filePath,
                    line: line,
                    column: column
                )
                return
            }
            yield(&value)
            self = `case`.root(embedding: value)
        }
    #endif
}

extension CasePathable where AllCasePaths: CasePathReflectable<Self> {
    public var `case`: PartialCaseKeyPath<Self> {
        AllCasePaths._case(for: self)
    }

    public static var _allCaseKeyPaths: [PartialCaseKeyPath<Self>] {
        AllCasePaths._allCaseKeyPaths
    }
}

extension CasePathable {
    @available(*, deprecated, message: "Implement 'case' instead")
    public var `case`: PartialCaseKeyPath<Self> {
        reportIssue(
            """
            '\(Self.self)' does not implement 'case' and cannot reflect a case key path from a value. \
            Implement 'var case: PartialCaseKeyPath<Self>' in its 'CasePathable' conformance.
            """
        )
        return \.self
    }

    @available(*, deprecated, message: "Implement 'static _allCaseKeyPaths' instead")
    public static var _allCaseKeyPaths: [PartialCaseKeyPath<Self>] {
        []
    }
}

extension AnyCasePath {
    public init(_ keyPath: CaseKeyPath<Root, Value>) {
        let `case` = Case(keyPath)
        self.init(
            embed: { `case`.root(embedding: $0) },
            extract: { `case`._extract(from: $0) }
        )
    }
}

extension AnyCasePath where Value: CasePathable {
    public subscript<AppendedValue>(
        dynamicMember keyPath: KeyPath<Value.AllCasePaths, AnyCasePath<Value, AppendedValue>>
    ) -> AnyCasePath<Root, AppendedValue> {
        AnyCasePath<Root, AppendedValue>(
            prism: prism.appending(Value.allCasePaths[keyPath: keyPath].prism)
        )
    }
}
