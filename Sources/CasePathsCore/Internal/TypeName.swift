package func typeName(_ type: Any.Type) -> String {
    var name = _typeName(type, qualified: true)
        .replacing(/\(unknown context at \$[[:xdigit:]]+\)\./, with: "")
    for _ in 1...10 {
        let abbreviated =
            name
            .replacing(/\bSwift.Optional<([^><]+)>/.wordBoundaryKind(.simple)) { "\($0.1)?" }
            .replacing(/\bSwift.Array<([^><]+)>/.wordBoundaryKind(.simple)) { "[\($0.1)]" }
            .replacing(/\bSwift.Dictionary<([^,<]+), ([^><]+)>/.wordBoundaryKind(.simple)) {
                "[\($0.1): \($0.2)]"
            }
        if abbreviated == name { break }
        name = abbreviated
    }
    return name.replacing(/\w+\.([\w.]+)/) { $0.1 }
}
