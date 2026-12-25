public import Logging

public struct LogRecord {
    public var level: Logger.Level

    public var message: Logger.Message

    public var metadata: Logger.Metadata?

    public var source: String

    public var file: String

    public var function: String

    public var line: UInt

    public var label: String

    public var loggerLevel: Logger.Level

    public var loggerMetadata: Logger.Metadata

    public var metadataProvider: Logger.MetadataProvider?

    public init(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata? = nil,
        source: String,
        file: String,
        function: String,
        line: UInt,
        label: String,
        loggerLevel: Logger.Level,
        loggerMetadata: Logger.Metadata,
        metadataProvider: Logger.MetadataProvider? = nil
    ) {
        self.level = level
        self.message = message
        self.metadata = metadata
        self.source = source
        self.file = file
        self.function = function
        self.line = line
        self.label = label
        self.loggerLevel = loggerLevel
        self.loggerMetadata = loggerMetadata
        self.metadataProvider = metadataProvider
    }
}

extension LogRecord {
    public mutating func allMetadata() -> [String: Logger.MetadataValue] {
        (metadata ?? [:])
            .merging(loggerMetadata) { own, _ in own }
            .merging(metadataProvider?.get() ?? [:]) { own, _ in own }
    }
}
