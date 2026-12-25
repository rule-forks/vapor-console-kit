public struct AsyncCommands: Sendable {
    public var commands: [String: any AnyAsyncCommand]

    public var defaultCommand: (any AnyAsyncCommand)?

    public var enableAutocomplete: Bool

    public init(
        commands: [String: any AnyAsyncCommand] = [:],
        defaultCommand: (any AnyAsyncCommand)? = nil,
        enableAutocomplete: Bool = false
    ) {
        self.commands = commands
        self.defaultCommand = defaultCommand
        self.enableAutocomplete = enableAutocomplete
    }
}

extension AsyncCommands {
    public mutating func use(_ command: any AnyAsyncCommand, as name: String, isDefault: Bool = false) {
        commands[name] = command
        if isDefault {
            defaultCommand = command
        }
    }

    public func group(help: String = "") -> any AsyncCommandGroup {
        var group = Group(commands: commands, defaultCommand: defaultCommand, help: help)
        if enableAutocomplete {
            group.commands["autocomplete"] = GenerateAsyncAutocompleteCommand(rootCommand: group)
            group.commands["autocomplete"] = GenerateAsyncAutocompleteCommand(rootCommand: group)
        }
        return group
    }
}
