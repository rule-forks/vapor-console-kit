#if os(Linux) || (os(macOS) && DEBUG)
    #if canImport(Darwin)
        import Darwin
    #else
        import Glibc
    #endif

    func linux_readpassphrase(into buffer: UnsafeMutablePointer<CChar>, count: Int) -> Bool {
        let terminal = unsafe open("/dev/tty", O_RDWR)
        guard terminal >= 0 else { return false }
        defer { close(terminal) }

        var original = termios()
        guard unsafe tcgetattr(terminal, &original) == 0 else { return false }
        var silent = original
        silent.c_lflag &= ~tcflag_t(ECHO | ECHONL)
        _ = unsafe tcsetattr(terminal, TCSAFLUSH, &silent)

        unsafe SignalCounts.received.reset()
        var recovery = sigaction { unsafe SignalCounts.received[$0] += 1 }
        let saved = linux_readpassphrase_installHandlers(linux_readpassphrase_signals, &recovery)

        var length = 0
        var result = 1
        var character: CChar = 0
        while length < count - 1, result == 1, character != 0x0A, character != 0x0D {
            result = unsafe read(terminal, &character, 1)
            if result == 1 {
                unsafe buffer[length] = character
                length += 1
            }
        }
        unsafe buffer[length] = 0
        let failure = errno
        _ = unsafe write(terminal, "\n", 1)

        if silent.c_lflag != original.c_lflag {
            let stopped = unsafe SignalCounts.received[SIGTTOU]
            while unsafe tcsetattr(terminal, TCSAFLUSH, &original) == -1, errno == EINTR,
                unsafe SignalCounts.received[SIGTTOU] == 0
            {}
            unsafe SignalCounts.received[SIGTTOU] = stopped
        }
        linux_readpassphrase_restoreHandlers(linux_readpassphrase_signals, saved)

        for signal in linux_readpassphrase_signals where unsafe SignalCounts.received[signal] != 0 {
            kill(getpid(), signal)
        }
        if failure != 0 {
            errno = failure
        }
        return result != -1
    }

    let linux_readpassphrase_signals: [Int32] = [
        SIGALRM, SIGHUP, SIGINT, SIGPIPE, SIGQUIT, SIGTERM, SIGTSTP, SIGTTIN, SIGTTOU,
    ]

    func linux_readpassphrase_installHandlers(_ signals: [Int32], _ handler: inout sigaction) -> [sigaction] {
        signals.map { signal in
            var previous = sigaction()
            unsafe sigaction(signal, &handler, &previous)
            return previous
        }
    }

    func linux_readpassphrase_restoreHandlers(_ signals: [Int32], _ saved: [sigaction]) {
        precondition(signals.count == saved.count, "Each signal must have exactly one saved disposition")
        for (signal, action) in zip(signals, saved) {
            var action = action
            unsafe sigaction(signal, &action, nil)
        }
    }

    extension sigaction {
        fileprivate init(_ handler: @escaping @convention(c) (Int32) -> Void) {
            self.init()
            unsafe sigemptyset(&sa_mask)
            #if canImport(Darwin)
                unsafe __sigaction_u.__sa_handler = handler
            #else
                unsafe __sigaction_handler.sa_handler = handler
            #endif
        }
    }
#endif
