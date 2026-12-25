import Lock

@propertyWrapper
public final class Argument<Value>: AnyArgument, Sendable
where Value: LosslessStringConvertible & Sendable {
    public let name: String

    public let help: String

    public let completion: CompletionAction

    // SAFETY: a signature is `Sendable` and its values are set after `init()`, through this reference, by any thread.
    private let value: Lock<Value?>

    public init(name: String, help: String = "", completion: CompletionAction = .default) {
        self.name = name
        self.help = help
        self.completion = completion
        self.value = Lock(nil)
    }

    public var projectedValue: Argument<Value> { self }

    public var wrappedValue: Value {
        guard let value = value.withLock({ $0 }) else {
            fatalError("Argument \(name) was not initialized")
        }
        return value
    }
}

extension Argument {
    public var initialized: Bool {
        value.withLock { $0 != nil }
    }

    func load(from input: inout CommandInput) throws {
        guard let argument = input.nextArgument() else {
            throw CommandError.missingRequiredArgument(name)
        }
        guard let loaded = Value(argument) else {
            throw CommandError.invalidArgumentType(name, type: Value.self)
        }
        value.withLock { $0 = loaded }
    }

    var completionInfo: CompletionSignatureValueInfo {
        CompletionSignatureValueInfo(name: name, help: help, action: completion)
    }
}
