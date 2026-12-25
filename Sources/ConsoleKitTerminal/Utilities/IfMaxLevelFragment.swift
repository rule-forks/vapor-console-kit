public import Logging

public struct IfMaxLevelFragment<T: LoggerFragment>: LoggerFragment {
    public let maxLevel: Logger.Level

    public let fragment: T

    public init(_ fragment: T, maxLevel: Logger.Level) {
        self.fragment = fragment
        self.maxLevel = maxLevel
    }
}

extension IfMaxLevelFragment {
    public func hasContent(record: inout LogRecord) -> Bool {
        record.loggerLevel <= maxLevel && fragment.hasContent(record: &record)
    }

    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        guard record.loggerLevel <= maxLevel else { return }
        fragment.write(&record, to: &output)
    }
}
