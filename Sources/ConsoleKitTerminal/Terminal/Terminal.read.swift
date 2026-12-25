#if canImport(Darwin)
    import Darwin
#else
    import Glibc
#endif

extension Terminal {
    func passphrase() -> String {
        let entry = String(unsafeUninitializedCapacity: 1024) { buffer in
            unsafe buffer.withMemoryRebound(to: CChar.self) { characters in
                guard let start = characters.baseAddress else { return 0 }
                while unsafe !Self.read(into: start, count: characters.count) {
                    guard errno == EINTR else { return 0 }
                }
                return unsafe strlen(start)
            }
        }
        return entry.hasSuffix("\n") ? String(entry.dropLast()) : entry
    }

    private static func read(into start: UnsafeMutablePointer<CChar>, count: Int) -> Bool {
        #if canImport(Darwin)
            return unsafe readpassphrase("", start, count, RPP_REQUIRE_TTY) != nil
        #else
            return unsafe linux_readpassphrase(into: start, count: count)
        #endif
    }
}
