extension Console {
    public func center(_ string: String, padding: Character = " ") -> String {
        center(string.split(separator: "\n").map(String.init)).joined(separator: "\n")
    }

    public func center(_ strings: [String], padding: Character = " ") -> [String] {
        let longest = strings.lazy.map(\.count).max() ?? 0
        let margin = String(repeating: padding, count: max(0, (size.width - longest) / 2))
        return strings.map { margin + $0 }
    }
}
