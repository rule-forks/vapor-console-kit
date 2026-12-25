public enum CommandError: Error, Equatable, CustomStringConvertible, CustomDebugStringConvertible {
    case missingCommand

    case unknownCommand(String, available: [String])

    case missingRequiredArgument(String)

    case invalidArgumentType(String, type: any Any.Type)

    case invalidOptionType(String, type: any Any.Type)

    case unknownInput(String)
}

extension CommandError {
    public static func == (lhs: CommandError, rhs: CommandError) -> Bool {
        switch (lhs, rhs) {
        case (.missingCommand, .missingCommand):
            true

        case (.unknownCommand(let left, let leftAvailable), .unknownCommand(let right, let rightAvailable)):
            left == right && Set(leftAvailable) == Set(rightAvailable)

        case (.missingRequiredArgument(let left), .missingRequiredArgument(let right)),
            (.unknownInput(let left), .unknownInput(let right)):
            left == right

        case (.invalidArgumentType(let left, let leftType), .invalidArgumentType(let right, let rightType)),
            (.invalidOptionType(let left, let leftType), .invalidOptionType(let right, let rightType)):
            left == right && leftType == rightType

        default:
            false
        }
    }
}

extension CommandError {
    public var description: String {
        switch self {
        case .missingCommand:
            return "Missing command"

        case .unknownCommand(_, let available) where available.isEmpty:
            return "Executable doesn't take a command"

        case .unknownCommand(let command, let available):
            let suggestions =
                available
                .map { (name: $0, distance: $0.levenshteinDistance(to: command)) }
                .filter { $0.distance < 3 }
                .sorted { $0.distance < $1.distance }
                .map { "\n\t" + $0.name }
            guard !suggestions.isEmpty else { return "Unknown command `\(command)`" }
            return "Unknown command `\(command)`\n\nDid you mean this?\n\(suggestions.joined())"

        case .missingRequiredArgument(let argument):
            return "Missing required argument: \(argument)"

        case .invalidArgumentType(let argument, let type):
            return "Could not convert argument for `\(argument)` to \(type)"

        case .invalidOptionType(let option, let type):
            return "Could not convert option for `\(option)` to \(type)"

        case .unknownInput(let input):
            return "Input not recognized: \(input)"
        }
    }
}

extension CommandError {
    public var debugDescription: String {
        switch self {
        case .missingCommand: ".missingCommand"
        case .unknownCommand(let command, let available): #".unknownCommand("\#(command)", available: \#(available))"#
        case .missingRequiredArgument(let argument): #".missingRequiredArgument("\#(argument)")"#
        case .invalidArgumentType(let argument, let type): #".invalidArgumentType("\#(argument)", type: \#(type))"#
        case .invalidOptionType(let option, let type): #".invalidOptionType("\#(option)", type: \#(type))"#
        case .unknownInput(let input): #".unknownInput("\#(input)")"#
        }
    }
}
