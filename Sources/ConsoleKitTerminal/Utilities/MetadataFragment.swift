import Logging

public struct MetadataFragment: LoggerFragment {
    public init() {}
}

extension MetadataFragment {
    public func hasContent(record: inout LogRecord) -> Bool {
        !record.allMetadata().isEmpty
    }

    public func write(_ record: inout LogRecord, to output: inout FragmentOutput) {
        let metadata = record.allMetadata()
        guard !metadata.isEmpty else { return }
        let entries = metadata.sorted { $0.key < $1.key }.map { "\($0): \($1.unquoted)" }
        output += "[\(entries.joined(separator: ", "))]".consoleText()
        output.needsSeparator = true
    }
}

extension Logger.MetadataValue {
    fileprivate var unquoted: String {
        switch self {
        case .array(let values): "[\(values.map(\.unquoted).joined(separator: ", "))]"
        case .dictionary(let entries): "[\(entries.map { "\($0): \($1.unquoted)" }.joined(separator: ", "))]"
        case .string(let text): text
        case .stringConvertible(let value): "\(value)"
        }
    }
}
