extension Console {
    public func pushEphemeral() {
        depth += 1
        levels[depth] = 0
    }

    public func popEphemeral() {
        precondition(depth > 0, "popEphemeral() must be called (once) after pushEphemeral()")
        if let lines = levels[depth], lines > 0 {
            clear(lines: lines)
        }
        levels[depth] = nil
        depth -= 1
    }

    public func didOutputLines(count: Int) {
        guard depth > 0 else { return }
        levels[depth, default: 0] += count
    }

    private var depth: Int {
        get { userInfo["depth"] as? Int ?? 0 }
        set { userInfo["depth"] = newValue }
    }

    private var levels: [Int: Int] {
        get { userInfo["levels"] as? [Int: Int] ?? [:] }
        set { userInfo["levels"] = newValue }
    }
}
