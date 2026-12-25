public struct Commands: Sendable {
    public var commands: [String: any AnyCommand]

    public var defaultCommand: (any AnyCommand)?

    public var enableAutocomplete: Bool

    public init(
        commands: [String: any AnyCommand] = [:],
        defaultCommand: (any AnyCommand)? = nil,
        enableAutocomplete: Bool = false
    ) {
        self.commands = commands
        self.defaultCommand = defaultCommand
        self.enableAutocomplete = enableAutocomplete
    }
}

extension Commands {
    public mutating func use(_ command: any AnyCommand, as name: String, isDefault: Bool = false) {
        commands[name] = command
        if isDefault {
            defaultCommand = command
        }
    }

    public func group(help: String = "") -> any CommandGroup {
        var group = Group(commands: commands, defaultCommand: defaultCommand, help: help)
        if enableAutocomplete {
            group.commands["autocomplete"] = GenerateAutocompleteCommand(rootCommand: group)
            group.commands["autocomplete"] = GenerateAutocompleteCommand(rootCommand: group)
        }
        return group
    }
}
