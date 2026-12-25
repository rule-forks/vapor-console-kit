public struct LoggerSourceFragment: LoggerFragment {
    public init() {}
}

extension LoggerSourceFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += record.source.consoleText()
        output.needsSeparator = true
    }
}
