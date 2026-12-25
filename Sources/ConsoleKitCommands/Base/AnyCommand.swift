public protocol AnyCommand: Sendable, AnyAsyncCommand {
    var help: String { get }

    func run(using context: inout CommandContext) throws

    func outputAutoComplete(using context: inout CommandContext) throws

    func outputHelp(using context: inout CommandContext) throws

    func renderCompletionFunctions(using context: CommandContext, shell: Shell) -> String
}

extension AnyCommand {
    public func outputAutoComplete(using context: inout CommandContext) {}

    public func outputHelp(using context: inout CommandContext) {}

    public func renderCompletionFunctions(using context: CommandContext, shell: Shell) -> String {
        ""
    }

    public func renderCompletionScript(using context: CommandContext, shell: Shell) -> String {
        context.input.completionScript(renderCompletionFunctions(using: context, shell: shell), for: shell)
    }

    public func run(using context: inout CommandContext) async throws {
        try runWithoutWaiting(using: &context)
    }

    private func runWithoutWaiting(using context: inout CommandContext) throws {
        try run(using: &context)
    }
}
