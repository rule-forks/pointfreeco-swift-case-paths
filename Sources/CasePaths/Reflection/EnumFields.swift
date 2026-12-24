@unsafe
struct EnumFields {
    let ptr: UnsafeRawPointer
}

extension EnumFields {
    func record(at index: UInt32) -> EnumFieldRecord {
        let size = unsafe Int(ptr.load(fromByteOffset: 2 * 4 + 2, as: UInt16.self))
        return unsafe EnumFieldRecord(ptr: ptr + 4 * 4 + Int(index) * size)
    }
}
