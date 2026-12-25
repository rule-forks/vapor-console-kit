public import Logging

public struct ConsoleFragmentLogger<T: LoggerFragment>: LogHandler, Sendable {
    public let label: String

    public var metadata: Logger.Metadata

    public var metadataProvider: Logger.MetadataProvider?

    public var logLevel: Logger.Level

    public let console: any Console

    private var storedFragment: T

    public init(
        fragment: T = defaultLoggerFragment(),
        label: String,
        console: any Console,
        level: Logger.Level = .debug,
        metadata: Logger.Metadata = [:]
    ) {
        self.init(
            fragment: fragment,
            label: label,
            console: console,
            level: level,
            metadata: metadata,
            metadataProvider: nil
        )
    }

    public init(
        fragment: T = defaultLoggerFragment(),
        label: String,
        console: any Console,
        level: Logger.Level = .debug,
        metadata: Logger.Metadata = [:],
        metadataProvider: Logger.MetadataProvider?
    ) {
        self.storedFragment = fragment
        self.label = label
        self.metadata = metadata
        self.logLevel = level
        self.console = console
        self.metadataProvider = metadataProvider
    }
}

extension ConsoleFragmentLogger {
    public var fragment: T {
        get { storedFragment }
        @available(*, deprecated, message: "Setting ConsoleFragmentLogger's fragment after creation is deprecated.")
        set { storedFragment = newValue }
    }

    public subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { metadata[key] }
        set { metadata[key] = newValue }
    }

    public func log(event: LogEvent) {
        var output = FragmentOutput()
        var record = LogRecord(
            level: event.level,
            message: event.message,
            metadata: event.metadata,
            source: event.source,
            file: event.file,
            function: event.function,
            line: event.line,
            label: label,
            loggerLevel: logLevel,
            loggerMetadata: metadata,
            metadataProvider: metadataProvider
        )
        fragment.write(&record, to: &output)
        console.output(output.text)
    }
}
