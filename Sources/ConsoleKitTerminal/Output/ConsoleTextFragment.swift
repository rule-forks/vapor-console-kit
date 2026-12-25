public struct ConsoleTextFragment: Sendable {
    public var string: String

    public var style: ConsoleStyle

    public init(string: String, style: ConsoleStyle = .plain) {
        self.string = string
        self.style = style
    }
}
