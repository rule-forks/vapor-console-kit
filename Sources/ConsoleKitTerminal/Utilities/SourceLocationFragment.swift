public struct SourceLocationFragment: LoggerFragment {
    public init() {}
}

extension SourceLocationFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += "(" + "\(record.file):\(record.line)".consoleText() + ")"
        output.needsSeparator = true
    }
}
