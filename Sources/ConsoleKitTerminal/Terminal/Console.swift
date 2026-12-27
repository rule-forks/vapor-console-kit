public protocol Console: AnyObject, Sendable {
    var size: (width: Int, height: Int) { get }

    func input(isSecure: Bool) -> String

    func output(_ text: ConsoleText, newLine: Bool)

    func clear(_ type: ConsoleClear)

    func report(error: String, newLine: Bool)

    var userInfo: [AnySendableHashable: any Sendable] { get set }

    var supportsANSICommands: Bool { get }
}

#if canImport(Darwin)
    import Darwin
#elseif os(Windows)
    import CRT
#else
    import Kernel_Terminal
    import Terminal
#endif

extension Console {
    public var supportsANSICommands: Bool {
        #if canImport(Darwin)
            guard let name = unsafe getenv("TERM") else { return true }
            return unsafe !String(cString: name).hasPrefix("dumb")
        #elseif os(Windows)
            return unsafe _isatty(_fileno(stdout)) > 0
        #else
            return Terminal::Terminal.Stream.stdout.interactive()
        #endif
    }

    public var stylizedOutputOverride: Bool? {
        get { userInfo["stylizedOutputOverride"] as? Bool }
        set { userInfo["stylizedOutputOverride"] = newValue }
    }
}
