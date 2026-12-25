extension Console {
    public func output(_ text: ConsoleText) {
        output(text, newLine: true)
    }

    public func output(_ string: String, style: ConsoleStyle, newLine: Bool = true) {
        output(string.consoleText(style), newLine: newLine)
    }

    public func print(_ string: String = "", newLine: Bool = true) {
        output(string.consoleText(.plain), newLine: newLine)
    }

    public func info(_ string: String = "", newLine: Bool = true) {
        output(string.consoleText(.info), newLine: newLine)
    }

    public func success(_ string: String = "", newLine: Bool = true) {
        output(string.consoleText(.success), newLine: newLine)
    }

    public func warning(_ string: String = "", newLine: Bool = true) {
        output(string.consoleText(.warning), newLine: newLine)
    }

    public func error(_ string: String = "", newLine: Bool = true) {
        output(string.consoleText(.error), newLine: newLine)
    }
}
