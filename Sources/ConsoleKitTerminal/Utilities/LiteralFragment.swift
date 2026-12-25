public struct LiteralFragment: LoggerFragment {
    public let literal: ConsoleText

    public init(_ literal: ConsoleText) {
        self.literal = literal
    }
}

extension LiteralFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += literal
    }
}
