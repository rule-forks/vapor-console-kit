extension Commands {
    struct Group: CommandGroup {
        var commands: [String: any AnyCommand]

        let defaultCommand: (any AnyCommand)?

        let help: String
    }
}
