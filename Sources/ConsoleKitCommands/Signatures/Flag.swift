import Lock

@propertyWrapper
public final class Flag: AnyFlag {
    public let name: String

    public let help: String

    public let short: Character?

    // SAFETY: a signature is `Sendable` and its values are set after `init()`, through this reference, by any thread.
    private let value: Lock<Bool?>

    public init(name: String, short: Character? = nil, help: String = "") {
        self.name = name
        self.short = short
        self.help = help
        self.value = Lock(nil)
    }

    public var projectedValue: Flag { self }

    public var wrappedValue: Bool {
        guard let value = value.withLock({ $0 }) else {
            fatalError("Flag \(name) was not initialized")
        }
        return value
    }
}

extension Flag {
    public var initialized: Bool {
        value.withLock { $0 != nil }
    }

    func load(from input: inout CommandInput) throws {
        let isPresent = input.nextFlag(name: name, short: short)
        value.withLock { $0 = isPresent }
    }

    var completionInfo: CompletionSignatureValueInfo {
        CompletionSignatureValueInfo(name: name, help: help, labels: .init(name: name, short: short))
    }
}
