import Synchronization

func extractHelp<Root, Value>(
    _ embed: @escaping @Sendable (Value) -> Root
) -> @Sendable (Root) -> Value? {
    guard
        let metadata = EnumMetadata(Root.self),
        unsafe metadata.typeDescriptor.fields != nil
    else {
        assertionFailure("embed parameter must be a valid enum case initializer")
        return { _ in nil }
    }

    // SAFETY: the closure is called from any thread and its tag and strategy change together, so neither an actor nor
    // an atomic does; the lock is held only to copy or set them.
    let cache = Mutex(Cache())

    return { root in
        let rootTag = metadata.tag(of: root)

        if case (let cachedTag?, (isIndirect: let isIndirect, associatedValueType: let associatedValueType)?) =
            cache.withLock({
                ($0.tag, $0.strategy)
            })
        {
            guard rootTag == cachedTag else { return nil }
            return
                EnumMetadata
                .projection(of: root, isIndirect: isIndirect, associatedValueType: associatedValueType)?
                .value as? Value
        }

        guard
            let (value, isIndirect, type) = EnumMetadata.projection(of: root),
            let value = value as? Value
        else { return nil }

        let embedTag = metadata.tag(of: embed(value))
        cache.withLock {
            $0.tag = embedTag
            if embedTag == rootTag {
                $0.strategy = (isIndirect, type)
            }
        }
        return embedTag == rootTag ? value : nil
    }
}

func optionalPromotedExtractHelp<Root, Value>(
    _ embed: @escaping @Sendable (Value) -> Root?
) -> @Sendable (Root?) -> Value? {
    guard Root.self != Value.self else { return { root in root.flatMap { $0 as? Value } } }
    guard
        let metadata = EnumMetadata(Root.self),
        unsafe metadata.typeDescriptor.fields != nil
    else {
        assertionFailure("embed parameter must be a valid enum case initializer")
        return { _ in nil }
    }

    // SAFETY: the closure is called from any thread, so the tag it keeps is behind a lock, held only to copy or set it.
    let cachedTag = Mutex<UInt32?>(nil)

    return { optionalRoot in
        guard let root = optionalRoot else { return nil }

        let rootTag = metadata.tag(of: root)

        if let cachedTag = cachedTag.withLock({ $0 }) {
            guard rootTag == cachedTag else { return nil }
        }

        guard let value = EnumMetadata.project(root) as? Value
        else { return nil }

        guard let embedded = embed(value) else { return nil }
        let embedTag = metadata.tag(of: embedded)
        cachedTag.withLock { $0 = embedTag }
        return embedTag == rootTag ? value : nil
    }
}

func extractVoidHelp<Root>(_ root: Root) -> @Sendable (Root) -> Void? {
    guard
        let metadata = EnumMetadata(Root.self),
        unsafe metadata.typeDescriptor.fields != nil
    else {
        assertionFailure("value must be a valid enum case")
        return { _ in nil }
    }

    let cachedTag = metadata.tag(of: root)
    return { root in metadata.tag(of: root) == cachedTag ? () : nil }
}

func optionalPromotedExtractVoidHelp<Root>(_ root: Root?) -> @Sendable (Root?) -> Void? {
    guard
        let root,
        let metadata = EnumMetadata(Root.self),
        unsafe metadata.typeDescriptor.fields != nil
    else {
        assertionFailure("value must be a valid enum case")
        return { _ in nil }
    }

    let cachedTag = metadata.tag(of: root)
    return { root in root.flatMap(metadata.tag(of:)) == cachedTag ? () : nil }
}
