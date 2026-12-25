public import Logging

public typealias ConsoleLogger = ConsoleFragmentLogger<DefaultLoggerFragmentType>

public typealias DefaultLoggerFragmentType = AndFragment<
    AndFragment<
        AndFragment<
            IfMaxLevelFragment<LabelFragment>,
            AndFragment<SeparatorFragment<LevelFragment>, SeparatorFragment<MessageFragment>>
        >,
        SeparatorFragment<MetadataFragment>
    >,
    IfMaxLevelFragment<SeparatorFragment<SourceLocationFragment>>
>

public func defaultLoggerFragment() -> DefaultLoggerFragmentType {
    LabelFragment().maxLevel(.trace)
        .and(LevelFragment().separated(" ").and(MessageFragment().separated(" ")))
        .and(MetadataFragment().separated(" "))
        .and(SourceLocationFragment().separated(" ").maxLevel(.debug))
}

public func timestampDefaultLoggerFragment(
    timestampSource: some TimestampSource = SystemTimestampSource()
) -> some LoggerFragment {
    TimestampFragment(timestampSource).and(defaultLoggerFragment().separated(" "))
}

extension LoggingSystem {
    public static func bootstrap(
        console: any Console,
        level: Logger.Level = .info,
        metadata: Logger.Metadata = [:]
    ) {
        bootstrap(console: console, level: level, metadata: metadata, metadataProvider: nil)
    }

    public static func bootstrap(
        console: any Console,
        level: Logger.Level = .info,
        metadata: Logger.Metadata = [:],
        metadataProvider: Logger.MetadataProvider? = nil
    ) {
        bootstrap(
            fragment: defaultLoggerFragment(),
            console: console,
            level: level,
            metadata: metadata,
            metadataProvider: metadataProvider
        )
    }

    public static func bootstrap(
        fragment: some LoggerFragment,
        console: any Console,
        level: Logger.Level = .info,
        metadata: Logger.Metadata = [:],
        metadataProvider: Logger.MetadataProvider? = nil
    ) {
        bootstrap(
            { label, metadataProvider in
                ConsoleFragmentLogger(
                    fragment: fragment,
                    label: label,
                    console: console,
                    level: level,
                    metadata: metadata,
                    metadataProvider: metadataProvider
                )
            },
            metadataProvider: metadataProvider
        )
    }
}
