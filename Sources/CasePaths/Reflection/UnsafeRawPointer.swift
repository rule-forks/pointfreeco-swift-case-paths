var pointerSize: Int { MemoryLayout<UInt>.size }

extension UnsafeRawPointer {
    var relativePointer: UnsafeRawPointer? {
        let offset = unsafe Int(load(as: Int32.self))
        return offset == 0 ? nil : unsafe self + offset
    }
}
