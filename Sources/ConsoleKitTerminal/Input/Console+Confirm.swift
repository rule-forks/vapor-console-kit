extension Console {
    public func confirm(_ prompt: ConsoleText) -> Bool {
        var question = "y/n> "
        while true {
            output(prompt)
            output(question.consoleText(.info), newLine: false)
            if let answer = confirmOverride {
                output((answer ? "yes" : "no").consoleText(.warning))
                return answer
            }
            switch input().lowercased() {
            case "y", "yes": return true
            case "n", "no": return false
            default: question = "[y]es or [n]o> "
            }
        }
    }

    public var confirmOverride: Bool? {
        get { userInfo["confirmOverride"] as? Bool }
        set { userInfo["confirmOverride"] = newValue }
    }
}
