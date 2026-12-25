extension ConsoleText {
    public struct StringInterpolation: StringInterpolationProtocol {
        public var fragments: [ConsoleTextFragment]

        public init(literalCapacity: Int, interpolationCount: Int) {
            self.fragments = []
            fragments.reserveCapacity(interpolationCount * 2 + 1)
        }
    }
}

extension ConsoleText.StringInterpolation {
    public mutating func appendLiteral(_ literal: String) {
        fragments.append(ConsoleTextFragment(string: literal))
    }

    public mutating func appendInterpolation(_ value: String, style: ConsoleStyle = .plain) {
        fragments.append(ConsoleTextFragment(string: value, style: style))
    }

    public mutating func appendInterpolation(
        _ value: String,
        color: ConsoleColor?,
        background: ConsoleColor? = nil,
        isBold: Bool = false
    ) {
        appendInterpolation(value, style: ConsoleStyle(color: color, background: background, isBold: isBold))
    }
}
