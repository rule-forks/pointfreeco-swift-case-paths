@_spi(Reflection)
@safe
public struct EnumTypeDescriptor: Equatable {
    let ptr: UnsafeRawPointer
}

extension EnumTypeDescriptor {
    @_spi(Reflection)
    public static func == (lhs: Self, rhs: Self) -> Bool {
        unsafe lhs.ptr == rhs.ptr
    }

    var isGeneric: Bool {
        unsafe ptr.load(as: UInt32.self) & 0x80 != 0
    }

    var fields: EnumFields? {
        unsafe (ptr + 4 * 4).relativePointer.map { unsafe EnumFields(ptr: $0) }
    }
}
