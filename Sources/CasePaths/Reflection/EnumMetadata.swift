// SAFETY: the pointer is to a type's metadata, which the runtime makes once and never changes or frees.
@_spi(Reflection)
@safe
public struct EnumMetadata: @unchecked Sendable {
    let ptr: UnsafeRawPointer

    @_spi(Reflection)
    public init?(_ type: Any.Type) {
        let ptr = unsafe unsafeBitCast(type, to: UnsafeRawPointer.self)
        let kind = unsafe ptr.load(as: UInt.self)
        guard kind == 0x201 || kind == 0x202 else { return nil }
        unsafe self.ptr = ptr
    }
}

extension EnumMetadata {
    @_spi(Reflection)
    public var typeDescriptor: EnumTypeDescriptor {
        unsafe EnumTypeDescriptor(ptr: ptr.load(fromByteOffset: pointerSize, as: UnsafeRawPointer.self))
    }

    @_spi(Reflection)
    public func tag<Enum>(of value: Enum) -> UInt32 {
        withUnsafePointer(to: value) { unsafe witnesses.getEnumTag($0, ptr) }
    }

    @_spi(Reflection)
    public func associatedValueType(forTag tag: UInt32) -> Any.Type {
        guard
            let name = unsafe typeDescriptor.fields?.record(at: tag).typeName,
            let type = unsafe _getTypeByMangledNameInContext(
                name.ptr,
                name.length,
                genericContext: typeDescriptor.ptr,
                genericArguments: typeDescriptor.isGeneric ? ptr + 2 * pointerSize : nil
            )
        else { return Void.self }
        return type
    }

    @_spi(Reflection)
    public func caseName(forTag tag: UInt32) -> String? {
        unsafe typeDescriptor.fields?.record(at: tag).name
    }

    @_spi(Reflection)
    public static func project<Enum>(_ root: Enum) -> Any? {
        projection(of: root)?.value
    }
}

extension EnumMetadata {
    var witnesses: EnumWitnesses {
        unsafe EnumWitnesses(ptr: ptr.load(fromByteOffset: -pointerSize, as: UnsafeRawPointer.self))
    }

    static func projection<Enum>(
        of root: Enum,
        isIndirect: Bool? = nil,
        associatedValueType: Any.Type? = nil
    ) -> (value: Any, isIndirect: Bool, associatedValueType: Any.Type)? {
        guard let metadata = Self(Enum.self) else { return nil }
        let tag = metadata.tag(of: root)
        guard
            let isIndirect = unsafe isIndirect
                ?? metadata.typeDescriptor.fields?.record(at: tag).isIndirect
        else { return nil }
        let type = associatedValueType ?? unlabeled(metadata.associatedValueType(forTag: tag))

        var root = root
        return withUnsafeMutableBytes(of: &root) { bytes in
            guard let pointer = bytes.baseAddress else { return nil }
            unsafe metadata.witnesses.destructiveProjectEnumData(pointer, metadata.ptr)
            defer { unsafe metadata.witnesses.destructiveInjectEnumData(pointer, tag, metadata.ptr) }
            func open<T>(_ type: T.Type) -> T {
                if isIndirect {
                    unsafe pointer
                        .load(as: UnsafeRawPointer.self)
                        .load(fromByteOffset: 2 * pointerSize, as: type)
                } else {
                    unsafe pointer.load(as: type)
                }
            }
            let value: Any = _openExistential(type, do: open)
            return (value: value, isIndirect: isIndirect, associatedValueType: type)
        }
    }

    private static func unlabeled(_ type: Any.Type) -> Any.Type {
        let ptr = unsafe unsafeBitCast(type, to: UnsafeRawPointer.self)
        guard
            unsafe ptr.load(as: UInt.self) == 0x301,
            unsafe ptr.load(fromByteOffset: pointerSize, as: UInt.self) == 1
        else { return type }
        return unsafe ptr.load(fromByteOffset: 3 * pointerSize, as: Any.Type.self)
    }
}
