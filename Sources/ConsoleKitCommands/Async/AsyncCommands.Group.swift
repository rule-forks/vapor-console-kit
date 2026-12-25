extension AsyncCommands {
    struct Group: AsyncCommandGroup {
        var commands: [String: any AnyAsyncCommand]

        let defaultCommand: (any AnyAsyncCommand)?

        let help: String
    }
}
