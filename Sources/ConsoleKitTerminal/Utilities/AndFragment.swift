public struct AndFragment<T: LoggerFragment, U: LoggerFragment>: LoggerFragment {
    public let first: T

    public let second: U

    public init(_ first: T, _ second: U) {
        self.first = first
        self.second = second
    }
}

extension AndFragment {
    public func hasContent(record: inout LogRecord) -> Bool {
        first.hasContent(record: &record) || second.hasContent(record: &record)
    }

    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        first.write(&record, to: &output)
        second.write(&record, to: &output)
    }
}
