@_spi(Internals) public enum XCTModifyLocals {}

extension XCTModifyLocals {
    @TaskLocal public static var isExhaustive = true
}
