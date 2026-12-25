public protocol CommandGroup: AnyCommand, AsyncCommandGroup {
    var commands: [String: any AnyCommand] { get }

    var defaultCommand: (any AnyCommand)? { get }
}

extension CommandGroup {
    public var defaultCommand: (any AnyCommand)? { nil }

    public var commands: [String: any AnyAsyncCommand] {
        commands as [String: any AnyCommand]
    }

    public func run(using context: inout CommandContext) throws {
        let commands: [String: any AnyCommand] = commands
        guard let command = try context.popCommand(from: commands) ?? defaultCommand else {
            try outputHelp(using: &context)
            throw CommandError.missingCommand
        }
        try command.run(using: &context)
    }

    public func outputAutoComplete(using context: inout CommandContext) {
        context.outputAutoComplete(of: commands as [String: any AnyCommand])
    }

    public func outputHelp(using context: inout CommandContext) throws {
        let commands: [String: any AnyAsyncCommand] = commands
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
