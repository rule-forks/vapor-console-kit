public import Logging

public protocol LoggerFragment: Sendable {
    func hasContent(record: inout LogRecord) -> Bool

    func write(_ record: inout LogRecord, to output: inout FragmentOutput)
}

extension LoggerFragment {
    public func hasContent(record: inout LogRecord) -> Bool {
        true
    }

    public func maxLevel(_ level: Logger.Level) -> IfMaxLevelFragment<Self> {
        IfMaxLevelFragment(self, maxLevel: level)
    }

    public func and<T: LoggerFragment>(_ other: T) -> AndFragment<Self, T> {
        AndFragment(self, other)
    }

    public func prefixed(_ text: ConsoleText) -> AndFragment<LiteralFragment, Self> {
        AndFragment(LiteralFragment(text), self)
    }

    public func suffixed(_ text: ConsoleText) -> AndFragment<Self, LiteralFragment> {
        AndFragment(self, LiteralFragment(text))
    }

    public func separated(_ text: ConsoleText) -> SeparatorFragment<Self> {
        SeparatorFragment(text, fragment: self)
    }
}
