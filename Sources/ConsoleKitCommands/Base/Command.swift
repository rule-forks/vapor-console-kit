public protocol Command: AnyCommand {
    associatedtype Signature: CommandSignature

    func run(using context: CommandContext, signature: Signature) throws
}

extension Command {
    public func run(using context: inout CommandContext) throws {
        let signature: Signature = try context.signature()
        try run(using: context, signature: signature)
    }

    public func outputAutoComplete(using context: inout CommandContext) {
        Signature().outputAutoComplete(using: context)
    }

    public func outputHelp(using context: inout CommandContext) {
        context.outputUsage()
        Signature().outputHelp(help: help, using: &context)
    }

    public func renderCompletionFunctions(using context: CommandContext, shell: Shell) -> String {
        CompletionFunction(of: Signature(), input: context.input).text(for: shell)
    }
}
