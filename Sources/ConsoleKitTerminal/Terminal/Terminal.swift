import Console
import ECMA_48
import Lock

#if os(Windows)
    import WinSDK
#else
    import Kernel_Terminal
    import Terminal
#endif

public final class Terminal: Console, Sendable {
    // SAFETY: `Console` asks for a property that any thread reads and sets without waiting.
    private let storage: Lock<[AnySendableHashable: any Sendable]>

    public init() {
        self.storage = Lock([:])
    }
}

extension Terminal {
    public var userInfo: [AnySendableHashable: any Sendable] {
        get { storage.withLock { $0 } }
        set { storage.withLock { $0 = newValue } }
    }

    public var size: (width: Int, height: Int) {
        #if os(Windows)
            var info = CONSOLE_SCREEN_BUFFER_INFO()
            unsafe GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info)
            return (Int(info.dwSize.X), Int(info.dwSize.Y))
        #else
            do throws(Terminal::Terminal.Error) {
                let size = try Terminal::Terminal.Size.query(stream: .stdout)
                return (Int(size.columns), Int(size.rows))
            } catch {
                return (0, 0)
            }
        #endif
    }

    public func clear(_ type: ConsoleClear) {
        guard isStyled else { return }
        switch type {
        case .line: Swift::print(ECMA.`48`.Cursor.up() + ECMA.`48`.Screen.eraseLine(), terminator: "")
        case .screen: Swift::print(ECMA.`48`.Screen.erase(), terminator: "")
        }
        Console::Console.Output.flush()
    }

    public func input(isSecure: Bool) -> String {
        didOutputLines(count: 1)
        guard !isSecure else { return passphrase() }
        guard let line = readLine(strippingNewline: true) else {
            fatalError("Received EOF on stdin; unable to read input. Stopping here.")
        }
        return line
    }

    public func output(_ text: ConsoleText, newLine: Bool) {
        let isStyled = isStyled
        if isStyled {
            didOutputLines(count: text.lines(width: size.width) + (newLine ? 1 : 0))
        }
        Swift::print(isStyled ? text.terminalStylize() : text.description, terminator: newLine ? "\n" : "")
        Console::Console.Output.flush()
    }

    public func report(error: String, newLine: Bool) {
        Console::Console.Output.error(newLine ? error + "\n" : error)
    }

    private var isStyled: Bool {
        stylizedOutputOverride ?? supportsANSICommands
    }
}
