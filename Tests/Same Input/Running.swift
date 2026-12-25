import ConsoleKit
import Foundation

enum Running {
    static func context(_ session: Session, _ words: [String]) -> (Recorder, CommandContext) {
        Current.session = session
        let console = Recorder(answers: session.answers, width: session.width)
        return (console, CommandContext(console: console, input: CommandInput(arguments: [session.executable] + words)))
    }

    static func described(_ error: any Error) -> String {
        guard let error = error as? CommandError else { return "\(error)" }
        guard case .unknownCommand(let name, let available) = error else { return "\(error) \(error.debugDescription)" }
        return "\(CommandError.unknownCommand(name, available: available.sorted()))"
    }

    static func run(_ session: Session) throws -> String {
        let (console, context) = context(session, session.words)
        do {
            try console.run(session.group, with: context)
        } catch {
            return console.shown + "\nerror " + described(error)
        }
        return Writing.sorted(console.shown)
    }

    static func runAsync(_ session: Session) async throws -> String {
        let (console, context) = context(session, session.words)
        do {
            try await console.run(session.waitingGroup, with: context)
        } catch {
            return console.shown + "\nerror " + described(error)
        }
        return Writing.sorted(console.shown)
    }

    static func help(_ session: Session) throws -> String {
        var shown = ""
        for word in ["--help", "--autocomplete"] {
            for path in [[], ["test"], ["sub"], ["sub", "test"], ["autocomplete"]] {
                let (console, context) = context(session, path + [word])
                do {
                    try console.run(session.group, with: context)
                } catch {
                    shown += "error " + described(error)
                }
                shown += Writing.sorted(console.shown) + "\n"
            }
        }
        return shown
    }

    static func scripts(_ session: Session) throws -> String {
        let (_, context) = context(session, [])
        var shown = ""
        for shell in Shell.allCases {
            shown += session.group.renderCompletionScript(using: context, shell: shell)
            shown += session.waitingGroup.renderCompletionScript(using: context, shell: shell)
        }
        return shown
    }

    static func unknown(_ session: Session) -> String {
        session.words.map { word in
            let error = CommandError.unknownCommand(word, available: session.names + Session.commands + session.texts)
            return "\(error)\n\(error.debugDescription)"
        }.joined(separator: "\n") + "\(CommandError.unknownCommand("x", available: []))"
    }
}
