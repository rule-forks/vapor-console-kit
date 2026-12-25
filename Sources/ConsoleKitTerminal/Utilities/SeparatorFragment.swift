public struct SeparatorFragment<T: LoggerFragment>: LoggerFragment {
    public let literal: ConsoleText

    public var fragment: T

    public init(_ literal: ConsoleText, fragment: T) {
        self.literal = literal
        self.fragment = fragment
    }
}

extension SeparatorFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        if output.needsSeparator, fragment.hasContent(record: &record) {
            output.needsSeparator = false
            output += literal
        }
        fragment.write(&record, to: &output)
    }
}
