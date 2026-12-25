public import protocol ConsoleKitTerminal.Console

extension Console {
    public func run(_ command: any AnyCommand, input: CommandInput) throws {
        try run(command, with: CommandContext(console: self, input: input))
    }

    public func run(_ command: any AnyCommand, with context: CommandContext) throws {
        var context = context
        guard try !answers(command, using: &context) else { return }
        try command.run(using: &context)
    }

    public func run(_ command: any AnyAsyncCommand, input: CommandInput) async throws {
        try await run(command, with: CommandContext(console: self, input: input))
    }

    public func run(_ command: any AnyAsyncCommand, with context: CommandContext) async throws {
        var context = context
        guard try !answers(command, using: &context) else { return }
        try await command.run(using: &context)
    }

    private func answers(_ command: any AnyAsyncCommand, using context: inout CommandContext) throws -> Bool {
        let signature = try GlobalSignature(from: &context.input)
        if signature.no {
            confirmOverride = false
        } else if signature.yes {
            confirmOverride = true
        }

        if signature.help {
            try command.outputHelp(using: &context)
        } else if signature.autocomplete {
            try command.outputAutoComplete(using: &context)
        }
        return signature.help || signature.autocomplete
    }
}
