import CasePaths
import Testing

private enum Outer {
    struct Inner<Value> {}
}

@Suite
struct TypeNameTests {
    @Test
    func abbreviatesAndDropsModules() {
        let path = AnyCasePath<Outer.Inner<[Int?]>, [String: [Int]]>(
            embed: { _ in Outer.Inner() },
            extract: { _ in nil }
        )
        #expect(path.debugDescription == "AnyCasePath<Outer.Inner<[Int?]>, [String: [Int]]>")
    }
}
