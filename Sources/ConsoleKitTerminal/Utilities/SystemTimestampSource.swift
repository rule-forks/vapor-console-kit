public import Foundation

public struct SystemTimestampSource: TimestampSource {
    public init() {}
}

extension SystemTimestampSource {
    public func now() -> tm {
        var timestamp = time(nil)
        var local = unsafe tm()
        unsafe localtime_r(&timestamp, &local)
        return unsafe local
    }
}
