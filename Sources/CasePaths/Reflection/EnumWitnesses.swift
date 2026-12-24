@unsafe
struct EnumWitnesses {
    let ptr: UnsafeRawPointer
}

extension EnumWitnesses {
    var getEnumTag: @convention(c) (_ value: UnsafeRawPointer, _ metadata: UnsafeRawPointer) -> UInt32 {
        unsafe ptr.load(
            fromByteOffset: 10 * pointerSize + 2 * 4,
            as: (@convention(c) (UnsafeRawPointer, UnsafeRawPointer) -> UInt32).self
        )
    }

    var destructiveProjectEnumData: @convention(c) (_ value: UnsafeMutableRawPointer, _ metadata: UnsafeRawPointer) -> Void {
        unsafe ptr.load(
            fromByteOffset: 11 * pointerSize + 2 * 4,
            as: (@convention(c) (UnsafeMutableRawPointer, UnsafeRawPointer) -> Void).self
        )
    }

    var destructiveInjectEnumData: @convention(c) (_ value: UnsafeMutableRawPointer, _ tag: UInt32, _ metadata: UnsafeRawPointer) -> Void {
        unsafe ptr.load(
            fromByteOffset: 12 * pointerSize + 2 * 4,
            as: (@convention(c) (UnsafeMutableRawPointer, UInt32, UnsafeRawPointer) -> Void).self
        )
    }
}
