struct Cache: Sendable {
    var tag: UInt32?
    var strategy: (isIndirect: Bool, associatedValueType: Any.Type)?
}
