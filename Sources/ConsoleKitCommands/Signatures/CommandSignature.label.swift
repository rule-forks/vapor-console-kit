import ConsoleKitTerminal

extension CommandSignature {
    public func outputHelp(help: String, using context: inout CommandContext) {
        let console = context.console
        let (arguments, options, flags) = (arguments, options, flags)

        for argument in arguments {
            console.output("<\(argument.name)> ".consoleText(.warning), newLine: false)
        }
        for option in options {
            console.output("[\(Self.label(option.name, option.short))] ".consoleText(.success), newLine: false)
        }
        for flag in flags {
            console.output("[\(Self.label(flag.name, flag.short))] ".consoleText(.info), newLine: false)
        }
        console.print()

        if !help.isEmpty {
            console.print()
            console.print(help)
        }

        let padding = (values.lazy.map(\.name.count).max() ?? 0) + 2
        console.outputHelpList("Arguments:", of: arguments, style: .info, padding: padding)
        console.outputHelpList("Options:", of: options, style: .success, padding: padding)
        console.outputHelpList("Flags:", of: flags, style: .success, padding: padding)
    }

    func outputAutoComplete(using context: CommandContext) {
        let names = arguments.map(\.name) + options.map { "--" + $0.name }
        context.console.output(names.joined(separator: " "), style: .plain)
    }

    private static func label(_ name: String, _ short: Character?) -> String {
        "--\(name)" + (short.map { ",-\($0)" } ?? "")
    }
}
