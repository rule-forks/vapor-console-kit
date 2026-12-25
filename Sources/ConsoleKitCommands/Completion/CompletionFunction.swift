struct CompletionFunction {
    let input: CommandInput

    let arguments: [CompletionSignatureValueInfo]

    let subcommands: [(name: String, help: String)]

    init(of signature: some CommandSignature, input: CommandInput) {
        self.input = input
        self.arguments = [Self.help] + signature.values.sorted { $0.name < $1.name }.map(\.completionInfo)
        self.subcommands = []
    }

    init(of subcommands: [(name: String, help: String)], input: CommandInput) {
        self.input = input
        self.arguments = [Self.help]
        self.subcommands = subcommands
    }
}

extension CompletionFunction {
    private static var help: CompletionSignatureValueInfo {
        CompletionSignatureValueInfo(
            name: "help",
            help: "Show more information about this command",
            labels: .init(name: "help", short: "h")
        )
    }

    var name: String { input.completionFunctionName }

    func text(for shell: Shell) -> String {
        switch shell {
        case .bash: bash
        case .zsh: zsh
        }
    }
}
