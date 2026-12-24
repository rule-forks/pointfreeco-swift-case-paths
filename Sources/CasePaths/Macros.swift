@attached(extension, conformances: CasePathable, CasePathIterable)
@attached(member, names: named(AllCasePaths), named(allCasePaths), named(_$Element))
public macro CasePathable() =
    #externalMacro(
        module: "CasePathsMacros",
        type: "CasePathableMacro"
    )
