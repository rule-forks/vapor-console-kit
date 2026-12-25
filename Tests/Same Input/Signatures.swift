import ConsoleKit

enum Current {
    nonisolated(unsafe) static var session: Session?

    static func name(_ at: Int) -> String { session?.names[at] ?? "" }
    static func short(_ at: Int) -> Character? { session?.shorts[at] }
    static func help(_ at: Int) -> String { session?.helps[at] ?? "" }
}

protocol Shown: CommandSignature {
    var shown: String { get }
}

struct ArgumentFirst: Shown {
    @Argument(name: Current.name(0), help: Current.help(0), completion: .files()) var first: String
    @Option(name: Current.name(1), short: Current.short(1), help: Current.help(1)) var second: String?
    @Flag(name: Current.name(2), short: Current.short(2), help: Current.help(2)) var third: Bool
    var shown: String { "\(first.debugDescription) \(second.debugDescription) \($second.isPresent) \(third) \($first.initialized)" }
}

struct OptionFirst: Shown {
    @Option(name: Current.name(0), short: Current.short(0), help: Current.help(0), completion: .values(["a", "b c"])) var first: Int?
    @Argument(name: Current.name(1), help: Current.help(1), completion: .directories()) var second: String
    @Flag(name: Current.name(2), short: Current.short(2), help: Current.help(2)) var third: Bool
    @Argument(name: Current.name(3), help: Current.help(3)) var fourth: Double
    var shown: String { "\(first.debugDescription) \($first.isPresent) \(second.debugDescription) \(third) \(fourth)" }
}

struct Options: Shown {
    @Option(name: Current.name(0), short: Current.short(0), help: Current.help(0), completion: .files(withExtensions: ["txt", "md"])) var first: String?
    @Option(name: Current.name(1), short: Current.short(1), help: Current.help(1), completion: .values(of: Shell.self)) var second: Shell?
    @Option(name: Current.name(2), short: Current.short(2), help: Current.help(2), completion: [.bash: "compgen"]) var third: Bool?
    @Option(name: Current.name(3), short: Current.short(3), help: Current.help(3), completion: [.zsh: "_files"]) var fourth: Double?
    var shown: String { "\(first.debugDescription) \(second.debugDescription) \(third.debugDescription) \(fourth.debugDescription) \($fourth.isPresent)" }
}

struct Flags: Shown {
    @Flag(name: Current.name(0), short: Current.short(0), help: Current.help(0)) var first: Bool
    @Flag(name: Current.name(1), short: Current.short(1), help: Current.help(1)) var second: Bool
    @Flag(name: Current.name(2), short: Current.short(2), help: Current.help(2)) var third: Bool
    var shown: String { "\(first) \(second) \(third)" }
}

struct Waitless<Signature: Shown>: Command {
    let help: String
    func run(using context: CommandContext, signature: Signature) throws {
        context.console.output("\(context.input.executablePath) \(signature.shown)", style: .plain)
        context.console.output(context.console.confirm("Sure?") ? "sure" : "unsure", style: .plain)
    }
}

struct Waiting<Signature: Shown>: AsyncCommand {
    let help: String
    func run(using context: CommandContext, signature: Signature) async throws {
        context.console.output("\(context.input.executablePath) \(signature.shown)", style: .plain)
        context.console.output(context.console.confirm("Sure?") ? "sure" : "unsure", style: .plain)
    }
}

extension Session {
    var command: any AnyCommand {
        let help = helps[5]
        return switch order {
        case 0: Waitless<ArgumentFirst>(help: help)
        case 1: Waitless<OptionFirst>(help: help)
        case 2: Waitless<Options>(help: help)
        default: Waitless<Flags>(help: help)
        }
    }

    var waiting: any AnyAsyncCommand {
        let help = helps[5]
        return switch order {
        case 0: Waiting<ArgumentFirst>(help: help)
        case 1: Waiting<OptionFirst>(help: help)
        case 2: Waiting<Options>(help: help)
        default: Waiting<Flags>(help: help)
        }
    }

    var group: any AnyCommand {
        guard words.first.map(Self.commands.contains) ?? isDefault else { return command }
        var inner = Commands()
        inner.use(command, as: "test")
        var outer = Commands(enableAutocomplete: isAutocompleting)
        outer.use(command, as: "test", isDefault: isDefault)
        outer.use(inner.group(help: helps[4]), as: "sub")
        return outer.group(help: helps[3])
    }

    var waitingGroup: any AnyAsyncCommand {
        guard words.first.map(Self.commands.contains) ?? isDefault else { return waiting }
        var inner = AsyncCommands()
        inner.use(waiting, as: "test")
        var outer = AsyncCommands(enableAutocomplete: isAutocompleting)
        outer.use(waiting, as: "test", isDefault: isDefault)
        outer.use(inner.group(help: helps[4]), as: "sub")
        outer.use(command, as: "serve")
        return outer.group(help: helps[3])
    }
}
