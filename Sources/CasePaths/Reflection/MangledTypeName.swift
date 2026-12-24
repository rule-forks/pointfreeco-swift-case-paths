@unsafe
struct MangledTypeName {
    let ptr: UnsafePointer<UInt8>
}

extension MangledTypeName {
    var length: UInt {
        var end = unsafe ptr
        while true {
            switch unsafe end.pointee {
            case 0: return unsafe UInt(end - ptr)
            case 0x01...0x17: unsafe end += 5
            case 0x18...0x1f: unsafe end += 1 + pointerSize
            default: unsafe end += 1
            }
        }
    }
}
