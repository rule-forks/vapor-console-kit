public import Dispatch

public protocol ActivityIndicatorType: Sendable {
    func outputActivityIndicator(to console: any Console, state: ActivityIndicatorState)
}

extension ActivityIndicatorType {
    public func newActivity(for console: any Console, targetQueue: DispatchQueue? = nil) -> ActivityIndicator<Self> {
        ActivityIndicator(activity: self, console: console, targetQueue: targetQueue)
    }
}
