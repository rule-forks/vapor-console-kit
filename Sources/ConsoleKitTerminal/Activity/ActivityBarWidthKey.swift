struct ActivityBarWidthKey: Hashable {
}

extension Console {
    public var activityBarWidth: Int {
        get { userInfo[ActivityBarWidthKey()] as? Int ?? 25 }
        set { userInfo[ActivityBarWidthKey()] = newValue }
    }
}

extension ActivityBarWidthKey {
    func hash(into hasher: inout Hasher) {
        hasher.combine("ConsoleKit.ActivityBarWidthKey")
    }
}
