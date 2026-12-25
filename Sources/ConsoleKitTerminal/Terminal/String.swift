import Console

extension String {
    func terminalStylize(_ style: ConsoleStyle) -> String {
        guard style.color != nil || style.background != nil || style.isBold else { return self }
        return Console::Console.Style(style).apply(to: self, capability: .full)
    }
}
