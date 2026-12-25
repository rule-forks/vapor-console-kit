public import ConsoleKitTerminal

public struct CommandContext: Sendable {
    public var console: any Console

    public var input: CommandInput

    public var userInfo: [AnySendableHashable: any Sendable]

    public init(console: any Console, input: CommandInput) {
        self.console = console
        self.input = input
        self.userInfo = [:]
    }
}

extension CommandContext {
    mutating func signature<Signature: CommandSignature>() throws -> Signature {
        let signature = try Signature(from: &input)
        guard input.arguments.isEmpty else {
            throw CommandError.unknownInput(input.arguments.joined(separator: " "))
        }
        return signature
    }

    func outputUsage() {
        console.output("Usage: ".consoleText(.info) + input.executable.consoleText() + " ", newLine: false)
    }
}

extension CommandContext {
    mutating func popCommand<Command>(from commands: [String: Command]) throws(CommandError) -> Command? {
        guard !input.arguments.isEmpty else { return nil }
        let name = input.arguments.removeFirst()
        guard let command = commands[name] else {
            throw CommandError.unknownCommand(name, available: Array(commands.keys))
        }
        input.executablePath.append(name)
        return command
    }

    func outputAutoComplete<Command>(of commands: [String: Command]) {
        console.output(commands.keys.joined(separator: " "), style: .plain)
    }

    func outputHelp(_ help: String, of commands: [String: any AnyAsyncCommand]) {
        console.output("\("Usage:", style: .info) \(input.executable) ", newLine: false)
        console.output("\("<command>", style: .warning)", newLine: false)
        console.print()

        if !help.isEmpty {
            console.print()
            console.print(help)
        }

        if !commands.isEmpty {
            console.print()
            console.output("Commands:".consoleText(.success))
            let padding = (commands.keys.lazy.map(\.count).max() ?? 0) + 2
            for (name, command) in commands.sorted(by: { $0.key < $1.key }) {
                console.outputHelpListItem(name: name, help: command.help, style: .warning, padding: padding)
            }
        }

        console.print()
        console.print("Use `\(input.executable) ", newLine: false)
        console.output("<command>".consoleText(.warning), newLine: false)
        console.output(" [--help,-h]".consoleText(.success) + "` for more information on a command.")
    }
}
