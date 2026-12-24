protocol _AnyCase {
    func extractAny(from root: Any) -> Any?
}

extension Case: _AnyCase {
    func extractAny(from root: Any) -> Any? {
        self._extract(from: root)
    }
}
