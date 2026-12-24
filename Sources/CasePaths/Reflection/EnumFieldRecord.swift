@unsafe
struct EnumFieldRecord {
    let ptr: UnsafeRawPointer
}

extension EnumFieldRecord {
    var isIndirect: Bool {
        unsafe ptr.load(as: UInt32.self) & 1 != 0
    }

    var typeName: MangledTypeName? {
        unsafe (ptr + 4).relativePointer.map {
            unsafe MangledTypeName(ptr: $0.assumingMemoryBound(to: UInt8.self))
        }
    }

    var name: String? {
        unsafe (ptr + 2 * 4).relativePointer.map {
            unsafe String(cString: $0.assumingMemoryBound(to: CChar.self))
        }
    }
}
