public import Dispatch

public struct ProgressBar: ActivityBar {
    public var title: String

    public var currentProgress: Double
}

extension ProgressBar {
    public func renderActiveBar(tick: UInt, width: Int) -> ConsoleText {
        let left = Int(min(max(currentProgress, 0), 1) * Double(width))
        return "[\(String(repeating: "=", count: left))\(String(repeating: " ", count: width - left))]"
            .consoleText(.info)
    }
}

extension Console {
    public func progressBar(title: String, targetQueue: DispatchQueue? = nil) -> ActivityIndicator<ProgressBar> {
        ProgressBar(title: title, currentProgress: 0).newActivity(for: self, targetQueue: targetQueue)
    }
}
