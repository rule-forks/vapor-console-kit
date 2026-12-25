import Logging

public struct MessageFragment: LoggerFragment {
    public init() {}
}

extension MessageFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += record.message.description.consoleText()
        output.needsSeparator = true
    }
}
