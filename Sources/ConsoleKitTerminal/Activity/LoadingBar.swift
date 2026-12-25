public import Dispatch

public struct LoadingBar: ActivityBar {
    public var title: String
}

extension LoadingBar {
    public func renderActiveBar(tick: UInt, width: Int) -> ConsoleText {
        let last = width - 1
        let offset = Int(tick) % last
        let left = Int(tick) % (last * 2) < last ? offset : last - offset
        return "[\(String(repeating: " ", count: left))•\(String(repeating: " ", count: last - left))]"
            .consoleText(.info)
    }
}

extension Console {
    public func loadingBar(title: String, targetQueue: DispatchQueue? = nil) -> ActivityIndicator<LoadingBar> {
        LoadingBar(title: title).newActivity(for: self, targetQueue: targetQueue)
    }
}
