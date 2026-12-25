import Foundation

extension Console {
    public func wait(seconds: Double) {
        Thread.sleep(forTimeInterval: seconds)
    }
}
