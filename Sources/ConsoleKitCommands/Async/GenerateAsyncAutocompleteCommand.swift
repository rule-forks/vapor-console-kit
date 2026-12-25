struct GenerateAsyncAutocompleteCommand: AsyncCommand {
    let rootCommand: any AnyAsyncCommand
}

extension GenerateAsyncAutocompleteCommand {
    var help: String { AutocompleteSignature.help }

    func run(using context: CommandContext, signature: AutocompleteSignature) async throws {
        try signature.outputScript(of: rootCommand, using: context)
    }
}
