import IssueReporting

@available(*, deprecated, message: "Use 'CasePathable.modify' to mutate an expected case, instead.")
public func XCTModify<Wrapped>(
    _ optional: inout Wrapped?,
    _ message: @autoclosure () -> String = "",
    _ body: (inout Wrapped) throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    XCTModify(&optional, case: .some, message(), body, file: file, line: line)
}

@available(*, deprecated, message: "Use 'CasePathable.modify' to mutate an expected case, instead.")
public func XCTModify<Enum, Case>(
    _ enum: inout Enum,
    case keyPath: CaseKeyPath<Enum, Case>,
    _ message: @autoclosure () -> String = "",
    _ body: (inout Case) throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    _XCTModify(&`enum`, case: AnyCasePath(keyPath), message(), mutate: body, file: file, line: line)
}

func _XCTModify<Enum, Case>(
    _ enum: inout Enum,
    case casePath: AnyCasePath<Enum, Case>,
    _ message: @autoclosure () -> String = "",
    mutate body: (inout Case) throws(any Swift.Error) -> Void,
    file: StaticString,
    line: UInt
) {
    guard var value = casePath.extract(from: `enum`)
    else {
        let message = message()
        reportIssue(
            """
            XCTModify: Expected to extract value of type "\(typeName(Case.self))" from \
            "\(typeName(Enum.self))"\
            \(message.isEmpty ? "" : " - " + message) …

              Actual:
                \(`enum`)
            """,
            filePath: file,
            line: line
        )
        return
    }
    let before = value
    do throws(any Swift.Error) {
        try body(&value)
    } catch {
        reportIssue("Threw error: \(error)", filePath: file, line: line)
        return
    }

    if XCTModifyLocals.isExhaustive,
        let isEqual = _isEqual(before, value),
        isEqual
    {
        reportIssue(
            """
            XCTModify: Expected "\(typeName(Case.self))" value to be modified but it was unchanged.
            """,
            filePath: file,
            line: line
        )
    }

    `enum` = casePath.embed(value)
}
