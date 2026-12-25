public struct ConsoleStyle: Sendable {
    public let color: ConsoleColor?

    public let background: ConsoleColor?

    public let isBold: Bool

    public init(color: ConsoleColor? = nil, background: ConsoleColor? = nil, isBold: Bool = false) {
        self.color = color
        self.background = background
        self.isBold = isBold
    }
}

extension ConsoleStyle {
    public static var plain: ConsoleStyle { ConsoleStyle(color: nil) }

    public static var success: ConsoleStyle { ConsoleStyle(color: .green) }

    public static var info: ConsoleStyle { ConsoleStyle(color: .cyan) }

    public static var warning: ConsoleStyle { ConsoleStyle(color: .yellow) }

    public static var error: ConsoleStyle { ConsoleStyle(color: .red) }
}
