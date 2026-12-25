import ConsoleKitTerminal
import Foundation

struct AutocompleteSignature: CommandSignature {
    @Option(
        name: "shell",
        short: "s",
        help: """
            Generate a completion script for SHELL [ \(Shell.allCases.map(\.rawValue).joined(separator: " | ")) ].
            Defaults to the "SHELL" environment variable if possible.
            """,
        completion: .values(of: Shell.self)
    )
    var shell: Shell?

    @Option(
        name: "output",
        short: "o",
        help: """
            Write the completion script to the file at OUTPUT, overwriting its contents.
            Defaults to printing to stdout.
            """,
        completion: .files()
    )
    var output: String?

    @Flag(name: "quiet", short: "q", help: "Suppress any informational console output")
    var quiet: Bool
}

extension AutocompleteSignature {
    static let help = "Generate shell completion scripts for the executable"

    func outputScript(of rootCommand: any AnyAsyncCommand, using context: CommandContext) throws {
        guard let shell = shell ?? Self.environmentShell else {
            throw CommandError.missingRequiredArgument($shell.name)
        }
        var context = context
        context.input.executablePath = Array(context.input.executablePath.prefix(1))
        let script = rootCommand.renderCompletionScript(using: context, shell: shell)
        guard let output else {
            context.console.output(script, style: .plain)
            return
        }

        let file = URL(fileURLWithPath: output)
        try Data(script.utf8).write(to: file)
        guard !quiet else { return }
        context.console.info("\(shell) completion script written to `\(output)`")
        switch shell {
        case .bash:
            context.console.info("Add the following line to your `~/.bashrc` or `~/.bash_profile` to enable autocompletion:")
            context.console.output("[ -f \"\(output)\" ] && . \"\(output)\"", style: .plain)

        case .zsh:
            let expected = "_\(context.input.executableName)"
            if file.lastPathComponent != expected {
                context.console.warning(
                    "Note: The zsh completion script should be named `\(expected)` to be registered by `compinit`"
                )
            }
            let directory = file.deletingLastPathComponent().path
            context.console.info(
                "Add the following line to your `~/.zshrc` to add the `\(directory)` directory to your `fpath`:"
            )
            context.console.output("fpath=(\"\(directory)\" $fpath)", style: .plain)
        }
    }

    private static var environmentShell: Shell? {
        ProcessInfo.processInfo.environment["SHELL"]?.split(separator: "/").last.flatMap { Shell(String($0)) }
    }
}
