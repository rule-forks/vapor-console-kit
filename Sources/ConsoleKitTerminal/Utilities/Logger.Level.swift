public import Logging

extension Logger.Level {
    public var style: ConsoleStyle {
        switch self {
        case .trace, .debug: .plain
        case .info, .notice: .info
        case .warning: .warning
        case .error: .error
        case .critical: ConsoleStyle(color: .brightRed)
        }
    }

    @available(*, deprecated, renamed: "rawValue", message: "Use `Logger.Level.rawValue` instead")
    public var name: String {
        rawValue.uppercased()
    }
}

extension Logger.Level {
    var heading: String {
        switch self {
        case .trace: "[ TRACE ]"
        case .debug: "[ DEBUG ]"
        case .info: "[ INFO ]"
        case .notice: "[ NOTICE ]"
        case .warning: "[ WARNING ]"
        case .error: "[ ERROR ]"
        case .critical: "[ CRITICAL ]"
        }
    }
}
