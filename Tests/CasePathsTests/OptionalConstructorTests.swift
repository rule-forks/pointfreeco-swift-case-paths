import CasePaths
import Testing

struct OptionalConstructorTests {
    enum Action { case tap, scroll }

    @Test func `the empty case of an optional enum is found from its constructor`() {
        let path = AnyCasePath<Action?, Void>(unsafe: Optional<Action>.some(.tap))
        #expect(path.extract(from: .tap) != nil)
        #expect(path.extract(from: .scroll) == nil)
        #expect(path.extract(from: nil) == nil)
    }
}
