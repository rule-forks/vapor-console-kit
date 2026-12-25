public enum ConsoleClear {
    case screen

    case line
}

extension Console {
    public func clear(lines: Int) {
        for _ in 0..<lines {
            clear(.line)
        }
    }
}
