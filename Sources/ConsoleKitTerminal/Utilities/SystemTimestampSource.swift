public import Foundation

public struct SystemTimestampSource: TimestampSource {
    public init() {}
}

extension SystemTimestampSource {
    public func now() -> tm {
        #if os(Windows)
            var timestamp = __time64_t()
            var local = tm()
            _ = unsafe _time64(&timestamp)
            _ = unsafe _localtime64_s(&local, &timestamp)
            return local
        #else
            var timestamp = time(nil)
            var local = unsafe tm()
            unsafe localtime_r(&timestamp, &local)
            return unsafe local
        #endif
    }
}
