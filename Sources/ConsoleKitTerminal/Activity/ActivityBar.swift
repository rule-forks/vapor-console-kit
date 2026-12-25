public protocol ActivityBar: ActivityIndicatorType {
    var title: String { get }

    func renderActiveBar(tick: UInt, width: Int) -> ConsoleText
}

extension ActivityBar {
    public func outputActivityIndicator(to console: any Console, state: ActivityIndicatorState) {
        let bar: ConsoleText =
            switch state {
            case .ready: "[...]"
            case .active(let tick): renderActiveBar(tick: tick, width: console.activityBarWidth)
            case .success: "[Done]".consoleText(.success)
            case .failure: "[Failed]".consoleText(.error)
            }
        console.output(title.consoleText(.plain) + " " + bar)
    }

    @available(*, deprecated, message: "This value has no effect. Use `console.activityBarWidth` instead.")
    public static var width: Int {
        get { 25 }
        set { _ = newValue }
    }
}
