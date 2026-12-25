public struct LevelFragment: LoggerFragment {
    public init() {}
}

extension LevelFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += record.level.heading.consoleText(record.level.style)
        output.needsSeparator = true
    }
}
