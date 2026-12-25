import ConsoleKit
import Foundation
import Logging

enum Writing {
    static func sorted(_ shown: String) -> String {
        shown.split(separator: "\n").map { line in
            line.contains("Usage") || line.contains("[") ? String(line) : line.split(separator: " ").sorted().joined(separator: " ")
        }.joined(separator: "\n")
    }

    static func captured(_ descriptor: Int32, _ body: () -> Void) -> String {
        fflush(nil)
        let path = NSTemporaryDirectory() + "same-input-\(getpid())"
        let file = open(path, O_RDWR | O_CREAT | O_TRUNC, 0o600)
        let kept = dup(descriptor)
        dup2(file, descriptor)
        body()
        fflush(nil)
        dup2(kept, descriptor)
        close(kept)
        close(file)
        defer { unlink(path) }
        return String(decoding: (try? Data(contentsOf: URL(fileURLWithPath: path))) ?? Data(), as: UTF8.self).debugDescription
    }

    static func terminal(_ session: Session) -> String {
        [nil, true, false].map { style in
            captured(1) {
                let terminal = Terminal()
                terminal.stylizedOutputOverride = style
                terminal.output(session.text)
                terminal.pushEphemeral()
                terminal.output(session.text, newLine: false)
                terminal.print(session.texts[0])
                terminal.clear(.line)
                terminal.popEphemeral()
                terminal.clear(.screen)
                terminal.output("size \(terminal.size) \(terminal.supportsANSICommands)", style: session.styles[0])
            }
        }.joined(separator: "\n")
    }

    static func report(_ session: Session) -> String {
        captured(2) {
            for text in session.texts { Terminal().report(error: text, newLine: session.isDefault) }
        }
    }

    static func questions(_ session: Session) -> String {
        let console = Recorder(answers: session.answers, width: session.width)
        let answer = console.ask(session.text, isSecure: session.isDefault)
        console.confirmOverride = session.isAutocompleting ? nil : session.isDefault
        let isSure = console.confirm(session.text)
        let choice = console.choose(session.text, from: session.names)
        console.info(session.texts[0])
        let centered = console.center(session.texts[0], padding: "*") + console.center(session.texts, padding: "-").joined(separator: "|")
        return console.shown + "\n\(answer) \(isSure) \(choice) \(centered)"
    }

    static func activities(_ session: Session) -> String {
        let console = Recorder(width: session.width)
        console.activityBarWidth = session.width
        let loading = console.loadingBar(title: session.texts[0]).activity
        var progress = console.progressBar(title: session.texts[0]).activity
        progress.currentProgress = session.progress
        let custom = CustomActivity(frames: session.texts)
        let styled = CustomActivity(frames: session.isDefault ? [] : [session.text], success: "yes", failure: "no")
        for state in [.ready, .active(tick: session.tick), .success, .failure] as [ActivityIndicatorState] {
            loading.outputActivityIndicator(to: console, state: state)
            progress.outputActivityIndicator(to: console, state: state)
            custom.outputActivityIndicator(to: console, state: state)
            styled.outputActivityIndicator(to: console, state: state)
        }
        return console.shown
    }

    static func log(_ session: Session) -> String {
        let console = Recorder()
        let texts = session.texts
        let level = Logger.Level.allCases[Int(session.tick) % 7]
        func write(_ handler: some LogHandler) {
            var logger = Logger(label: session.executable) { _ in handler }
            logger.logLevel = level
            logger[metadataKey: "own"] = .string(texts[0])
            for level in Logger.Level.allCases {
                logger.log(
                    level: level,
                    "\(texts[0])",
                    metadata: [
                        "list": .array(texts.map { .string($0) }), "map": ["key": .stringConvertible(session.order)],
                        session.names[0]: "x",
                    ],
                    source: session.names[1],
                    file: texts.last ?? "",
                    line: session.tick
                )
            }
            logger.info("alone")
        }
        write(ConsoleLogger(label: session.executable, console: console))
        write(
            ConsoleFragmentLogger(
                fragment: LoggerSourceFragment().prefixed("<").suffixed(session.text).and(MetadataFragment().separated(" | "))
                    .and(LabelFragment().maxLevel(.info)),
                label: session.executable,
                console: console,
                metadata: ["given": "y"],
                metadataProvider: Logger.MetadataProvider { ["provided": "z", "own": "never"] }
            )
        )
        return console.shown
    }
}
