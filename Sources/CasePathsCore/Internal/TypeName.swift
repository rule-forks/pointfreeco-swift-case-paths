package func typeName(_ type: Any.Type) -> String {
    var name = Array(_typeName(type, qualified: true).utf8)
    name.removeUnknownContexts()
    for _ in 1...10 {
        let optionals = name.abbreviate("Swift.Optional<") { $0.optional(at: $1) }
        let arrays = name.abbreviate("Swift.Array<") { $0.array(at: $1) }
        let dictionaries = name.abbreviate("Swift.Dictionary<") { $0.dictionary(at: $1) }
        guard optionals || arrays || dictionaries else { break }
    }
    name.removeQualifiers()
    return String(decoding: name, as: UTF8.self)
}

extension UInt8 {
    fileprivate var isWord: Bool {
        switch self {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
            UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "_"), 0x80...:
            true

        default:
            false
        }
    }

    fileprivate var isHexDigit: Bool {
        switch self {
        case UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "a")...UInt8(ascii: "f"),
            UInt8(ascii: "A")...UInt8(ascii: "F"):
            true

        default:
            false
        }
    }
}

extension [UInt8] {
    private func has(_ text: String, at index: Int) -> Bool {
        var index = index
        for scalar in text.utf8 {
            guard index < count, self[index] == scalar else { return false }
            index += 1
        }
        return true
    }

    private func end(from start: Int, at stops: (UInt8) -> Bool) -> Int {
        var end = start
        while end < count, !stops(self[end]) { end += 1 }
        return end
    }

    fileprivate mutating func removeUnknownContexts() {
        let prefix = "(unknown context at $"
        var index = 0
        while index < count {
            guard has(prefix, at: index) else {
                index += 1
                continue
            }
            let digits = index + prefix.utf8.count
            let close = end(from: digits) { !$0.isHexDigit }
            guard close > digits, has(").", at: close) else {
                index += 1
                continue
            }
            removeSubrange(index..<(close + 2))
        }
    }

    private func argument(at start: Int) -> (range: Range<Int>, end: Int)? {
        let close = end(from: start) { $0 == UInt8(ascii: "<") || $0 == UInt8(ascii: ">") }
        guard close > start, close < count, self[close] == UInt8(ascii: ">") else { return nil }
        return (start..<close, close + 1)
    }

    fileprivate func optional(at start: Int) -> (replacement: [UInt8], end: Int)? {
        guard let wrapped = argument(at: start) else { return nil }
        var replacement = Array(self[wrapped.range])
        replacement.append(UInt8(ascii: "?"))
        return (replacement, wrapped.end)
    }

    fileprivate func array(at start: Int) -> (replacement: [UInt8], end: Int)? {
        guard let element = argument(at: start) else { return nil }
        var replacement: [UInt8] = [UInt8(ascii: "[")]
        replacement.append(contentsOf: self[element.range])
        replacement.append(UInt8(ascii: "]"))
        return (replacement, element.end)
    }

    fileprivate func dictionary(at start: Int) -> (replacement: [UInt8], end: Int)? {
        let comma = end(from: start) { $0 == UInt8(ascii: ",") || $0 == UInt8(ascii: "<") }
        guard comma > start, has(", ", at: comma), let value = argument(at: comma + 2)
        else { return nil }
        var replacement: [UInt8] = [UInt8(ascii: "[")]
        replacement.append(contentsOf: self[start..<comma])
        replacement.append(UInt8(ascii: ":"))
        replacement.append(UInt8(ascii: " "))
        replacement.append(contentsOf: self[value.range])
        replacement.append(UInt8(ascii: "]"))
        return (replacement, value.end)
    }

    fileprivate mutating func abbreviate(
        _ prefix: String,
        _ rewrite: ([UInt8], Int) -> (replacement: [UInt8], end: Int)?
    ) -> Bool {
        var changed = false
        var index = 0
        while index < count {
            guard
                has(prefix, at: index),
                index == 0 || !self[index - 1].isWord,
                let match = rewrite(self, index + prefix.utf8.count)
            else {
                index += 1
                continue
            }
            replaceSubrange(index..<match.end, with: match.replacement)
            index += match.replacement.count
            changed = true
        }
        return changed
    }

    fileprivate mutating func removeQualifiers() {
        var index = 0
        while index < count {
            guard self[index].isWord else {
                index += 1
                continue
            }
            let dot = end(from: index) { !$0.isWord }
            guard dot + 1 < count, self[dot] == UInt8(ascii: "."), self[dot + 1].isWord || self[dot + 1] == UInt8(ascii: ".")
            else {
                index = dot
                continue
            }
            removeSubrange(index...dot)
            index = end(from: index) { !($0.isWord || $0 == UInt8(ascii: ".")) }
        }
    }
}
