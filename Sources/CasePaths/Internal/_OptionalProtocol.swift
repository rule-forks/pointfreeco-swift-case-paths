@_documentation(visibility: private)
public protocol _OptionalProtocol {
    associatedtype Wrapped
    var optional: Wrapped? { get }
    init(_ some: Wrapped)
}

@_documentation(visibility: private)
extension Optional: _OptionalProtocol {
    public var optional: Wrapped? { self }
}
