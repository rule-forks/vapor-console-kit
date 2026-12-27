import Foundation

public struct TimestampFragment<S: TimestampSource>: LoggerFragment {
    let source: S

    public init(_ source: S = SystemTimestampSource()) {
        self.source = source
    }
}

extension TimestampFragment {
    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        output += timestamp.consoleText()
        output.needsSeparator = true
    }

    private var timestamp: String {
        withUnsafeTemporaryAllocation(of: CChar.self, capacity: 255) { buffer in
            #if os(Windows)
                var now = source.now()
            #else
                var now = unsafe source.now()
            #endif
            guard let start = buffer.baseAddress,
                unsafe strftime(start, buffer.count, "%Y-%m-%dT%H:%M:%S%z", &now) > 0
            else { return "<unknown>" }
            return unsafe String(cString: start)
        }
    }
}
