import SwiftDiagnostics
import SwiftSyntax

enum CasePathableMacroDiagnostic {
    case notAnEnum(any DeclGroupSyntax)
    case overloadedCaseName(String)
}

extension CasePathableMacroDiagnostic: DiagnosticMessage {
    var message: String {
        switch self {
        case .notAnEnum(let decl):
            return """
                '@CasePathable' cannot be applied to\
                \(decl.keywordDescription.map { " \($0)" } ?? "") type\
                \(decl.nameDescription.map { " '\($0)'" } ?? "")
                """

        case .overloadedCaseName(let name):
            return """
                '@CasePathable' cannot be applied to overloaded case name '\(name)'
                """
        }
    }

    var diagnosticID: MessageID {
        switch self {
        case .notAnEnum:
            return MessageID(domain: "MetaEnumDiagnostic", id: "notAnEnum")

        case .overloadedCaseName:
            return MessageID(domain: "MetaEnumDiagnostic", id: "overloadedCaseName")
        }
    }

    var severity: DiagnosticSeverity {
        switch self {
        case .notAnEnum:
            return .error

        case .overloadedCaseName:
            return .error
        }
    }

    func diagnose(at node: Syntax) -> Diagnostic {
        Diagnostic(node: node, message: self)
    }
}
