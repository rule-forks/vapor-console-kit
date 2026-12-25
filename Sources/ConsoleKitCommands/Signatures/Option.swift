import Lock

@propertyWrapper
public final class Option<Value>: AnyOption, Sendable
where Value: LosslessStringConvertible & Sendable {
    public let name: String

    public let help: String

    public let short: Character?

    public let completion: CompletionAction

    // SAFETY: a signature is `Sendable` and its values are set after `init()`, through this reference, by any thread.
    private let loaded: Lock<(value: Value?, isPresent: Bool)?>

    public init(
        name: String,
        short: Character? = nil,
        help: String = "",
        completion: CompletionAction = .default
    ) {
        self.name = name
        self.short = short
        self.help = help
        self.completion = completion
        self.loaded = Lock(nil)
    }

    public var projectedValue: Option<Value> { self }

    public var wrappedValue: Value? {
        guard let loaded = loaded.withLock({ $0 }) else {
            fatalError("Option \(name) was not initialized")
        }
        return loaded.value
    }
}

extension Option {
    public var isPresent: Bool {
        loaded.withLock { $0?.isPresent ?? false }
    }

    public var initialized: Bool {
        loaded.withLock { $0 != nil }
    }

    func load(from input: inout CommandInput) throws {
        let option = input.nextOption(name: name, short: short)
        let value = try option.value.map { text in
            guard let value = Value(text) else {
                throw CommandError.invalidOptionType(name, type: Value.self)
            }
            return value
        }
        loaded.withLock { $0 = (value, option.passedIn) }
    }

    var completionInfo: CompletionSignatureValueInfo {
        CompletionSignatureValueInfo(
            name: name,
            help: help,
            labels: .init(name: name, short: short),
            action: completion
        )
    }
}
