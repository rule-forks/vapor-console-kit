public struct CommandInput: Sendable {
    public var arguments: [String]

    public var executablePath: [String]

    public init(arguments: [String]) {
        precondition(!arguments.isEmpty, "At least one argument (the executable path) is required")
        self.executablePath = [arguments[0]]
        self.arguments = Array(arguments.dropFirst())
    }
}

extension CommandInput {
    public var executable: String {
        executablePath.joined(separator: " ")
    }
}

extension CommandInput {
    mutating func nextArgument() -> String? {
        guard let index = arguments.firstIndex(where: { !$0.hasPrefix("-") }) else { return nil }
        return arguments.remove(at: index)
    }

    mutating func nextFlag(name: String, short: Character?) -> Bool {
        guard let index = index(of: name, short: short) else { return false }
        arguments.remove(at: index)
        return true
    }

    mutating func nextOption(name: String, short: Character?) -> (value: String?, passedIn: Bool) {
        guard let index = index(of: name, short: short) else { return (nil, false) }
        guard index + 1 < arguments.count, arguments[index + 1].first != "-" else { return (nil, true) }
        let value = arguments[index + 1]
        arguments.removeSubrange(index...index + 1)
        return (value.first == "\\" ? String(value.dropFirst()) : value, true)
    }

    private func index(of name: String, short: Character?) -> Int? {
        arguments.firstIndex(of: "--\(name)") ?? short.flatMap { arguments.firstIndex(of: "-\($0)") }
    }
}

extension CommandInput {
    var executableName: String {
        let path = executablePath.first ?? ""
        return path.split(separator: "/").last.map(String.init) ?? path
    }

    var completionFunctionName: String {
        "_" + ([executableName] + executablePath.dropFirst()).joined(separator: "_")
    }

    func completionFunctions(
        of commands: [String: any AnyAsyncCommand],
        using context: CommandContext,
        shell: Shell
    ) -> String {
        let commands = commands.sorted { $0.key < $1.key }
        let own = CompletionFunction(of: commands.map { ($0.key, $0.value.help) }, input: self)
        let functions = commands.map { name, command in
            var context = context
            context.input.executablePath.append(name)
            return command.renderCompletionFunctions(using: context, shell: shell)
        }
        return ([own.text(for: shell)] + functions).joined(separator: "\n")
    }

    func completionScript(_ functions: String, for shell: Shell) -> String {
        switch shell {
        case .bash:
            """
            \(functions)
            complete -F _\(executableName) \(executableName)

            """

        case .zsh:
            """
            #compdef \(executableName)

            local context state state_descr line
            typeset -A opt_args

            \(functions)
            _\(executableName)

            """
        }
    }
}
