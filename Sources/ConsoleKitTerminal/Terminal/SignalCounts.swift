#if os(Linux) || (os(macOS) && DEBUG)
    #if canImport(Darwin)
        import Darwin
    #else
        import Glibc
    #endif

    // SAFETY: the memory is allocated once and never freed, and each count is a `sig_atomic_t`, which a signal handler may write.
    @unsafe
    struct SignalCounts: @unchecked Sendable {

        private let counts: UnsafeMutablePointer<sig_atomic_t>

        private init() {
            unsafe counts = .allocate(capacity: Int(NSIG))
            unsafe counts.initialize(repeating: 0, count: Int(NSIG))
        }
    }

    extension SignalCounts {
        subscript(signal: Int32) -> sig_atomic_t {
            get { unsafe counts[Int(signal)] }
            nonmutating set { unsafe counts[Int(signal)] = newValue }
        }

        func reset() {
            unsafe counts.update(repeating: 0, count: Int(NSIG))
        }
    }

    extension SignalCounts {
        static let received = unsafe SignalCounts()
    }
#endif
