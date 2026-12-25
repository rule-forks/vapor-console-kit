public enum Shell: String, LosslessStringConvertible, CaseIterable, Sendable {
    case bash

    case zsh
}

extension Shell {
    public var description: String { rawValue }

    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}
