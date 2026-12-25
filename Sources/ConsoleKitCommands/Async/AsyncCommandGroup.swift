public protocol AsyncCommandGroup: AnyAsyncCommand {
    var commands: [String: any AnyAsyncCommand] { get }

    var defaultCommand: (any AnyAsyncCommand)? { get }
}

extension AsyncCommandGroup {
    public var defaultCommand: (any AnyAsyncCommand)? { nil }

    public func run(using context: inout CommandContext) async throws {
        guard let command = try context.popCommand(from: commands) ?? defaultCommand else {
            try outputHelp(using: &context)
            throw CommandError.missingCommand
        }
        try await command.run(using: &context)
    }

    public func outputAutoComplete(using context: inout CommandContext) {
        context.outputAutoComplete(of: commands)
    }

    public func outputHelp(using context: inout CommandContext) throws {
        if let command = try context.popCommand(from: commands) {
            try command.outputHelp(using: &context)
        } else {
            context.outputHelp(help, of: commands)
        }
    }

    public func renderCompletionFunctions(using context: CommandContext, shell: Shell) -> String {
        context.input.completionFunctions(of: commands, using: context, shell: shell)
    }
}
