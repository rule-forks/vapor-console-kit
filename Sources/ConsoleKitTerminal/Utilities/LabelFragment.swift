public struct LabelFragment: LoggerFragment {
    public init() {}
}

extension LabelFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += "[ \(record.label) ]".consoleText()
        output.needsSeparator = true
    }
}
