struct GenerateAutocompleteCommand: Command {
    let rootCommand: any AnyCommand
}

extension GenerateAutocompleteCommand {
    var help: String { AutocompleteSignature.help }

    func run(using context: CommandContext, signature: AutocompleteSignature) throws {
        try signature.outputScript(of: rootCommand, using: context)
    }
}
