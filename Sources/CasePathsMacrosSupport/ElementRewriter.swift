import SwiftSyntax
import SwiftSyntaxBuilder

final class ElementRewriter: SyntaxRewriter {
    var didRewriteElement = false

    override func visit(_ node: IdentifierTypeSyntax) -> TypeSyntax {
        guard node.name.text == "Element"
        else { return super.visit(node) }
        didRewriteElement = true
        return super.visit(node.with(\.name, "_$Element"))
    }
}
