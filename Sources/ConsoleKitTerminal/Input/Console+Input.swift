extension Console {
    public func input() -> String {
        input(isSecure: false)
    }

    public func ask(_ prompt: ConsoleText, isSecure: Bool = false) -> String {
        output(prompt + .newLine + "> ".consoleText(.info), newLine: false)
        return input(isSecure: isSecure)
    }
}
