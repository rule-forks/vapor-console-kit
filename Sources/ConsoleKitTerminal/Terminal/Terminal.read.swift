#if canImport(Darwin)
    import Darwin
#elseif os(Windows)
    import CRT
#else
    import Glibc
#endif

#if os(Windows)
    extension Terminal {
        func passphrase() -> String {
            var entry = ""
            while entry.count < 32768 {
                let character = _getch()
                if character == 0x0D || character == 0x0A { break }
                if isprint(character) != 0, let scalar = Unicode.Scalar(UInt32(character)) {
                    entry.append(Character(scalar))
                }
            }
            return entry
        }
    }
#else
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
#endif
