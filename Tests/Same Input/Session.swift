import ConsoleKit
import Foundation

struct Session {
    var words: [String]
    var names: [String]
    var shorts: [Character?]
    var helps: [String]
    var executable: String
    var order: Int
    var texts: [String]
    var styles: [ConsoleStyle]
    var answers: [String]
    var width: Int
    var tick: UInt
    var progress: Double
    var isDefault: Bool
    var isAutocompleting: Bool

    static let values = [
        "foo", "42", "-7", "1.5", "true", "no", "", " ", "a b", "\\", "\\--bar", "\\-7", "\\\\x", "é", "e\u{301}x", "日本", "👨‍👩‍👧", "--", "-",
        "---", "--bar=baz", "-bvalue", "-nB", "0x1F", "+3", "bash", "zsh", "/tmp", "a\nb", "\r\n", "'q'",
    ]

    static let commands = ["test", "sub", "text", "tests", "autocomplete", "sup", "serve", "été", "a"]

    static let pieces = [
        "a", "word", " ", "  ", "\n", "\n\n", "\r\n", "\t", "'", "\"", "`", "(", ")", "{x}", "[y]", "\\", "$HOME", "é", "e\u{301}", "'\u{301}", "\u{301}", "日本語", "👨‍👩‍👧",
        "\u{1B}[31m", ":", "/", "%s", "\u{0}", "long words that fill a whole line of a narrow terminal",
    ]

    init(_ random: inout Random) {
        func text(_ random: inout Random, _ most: Int) -> String {
            (0..<random.number(0...most)).map { _ in random.pick(Self.pieces) }.joined()
        }
        var names: [String] = []
        while names.count < 5 {
            let name = random.pick(["foo", "bar", "baz", "bazaar", "count", "é", "a-b", "x_y", "verbose", "help", "yes", "output", "a"])
            if !names.contains(name) { names.append(name) }
        }
        self.names = names
        shorts = (0..<5).map { _ in random.chance(40) ? nil : random.pick(["b", "B", "f", "n", "h", "é", "x", "1"] as [Character]) }
        helps = (0..<6).map { _ in random.chance(20) ? "" : text(&random, 5) }
        executable = random.pick(["vapor", ".build/debug/run", "/usr/bin/my-app", "a b", "x"])
        order = random.number(0...3)
        words = random.chance(60) ? [random.pick(Self.commands)] : []
        if random.chance(30) { words.append(random.pick(Self.commands)) }
        for _ in 0..<random.number(0...7) {
            let at = random.number(0...4)
            switch random.number(0...9) {
            case 0...3: words.append("--" + names[at])
            case 4: words.append("-" + (shorts[at].map(String.init) ?? "z"))
            case 5: words.append(random.pick(["--help", "-h", "-y", "-n", "--yes", "--no", "--autocomplete", "--shell", "-s"]))
            default: words.append(random.pick(Self.values))
            }
        }
        texts = (0..<random.number(1...5)).map { _ in text(&random, 6) }
        styles = (0..<5).map { _ in
            ConsoleStyle(color: Self.color(&random), background: Self.color(&random), isBold: random.chance(30))
        }
        answers = (0..<random.number(0...4)).map { _ in
            random.pick(["y", "YES", "n", "No", "", "maybe", "1", "2", "0", "9", "-1", "+1", " 1", "x"])
        }
        width = random.pick([2, 3, 10, 25, 80])
        tick = UInt(random.number(0...200))
        progress = random.pick([0, 0.1, 0.5, 0.999, 1, 1.5, -1, .infinity, -.infinity, 1 / 3])
        isDefault = random.chance(30)
        isAutocompleting = random.chance(50)
    }

    static func color(_ random: inout Random) -> ConsoleColor? {
        let named: [ConsoleColor] = [
            .black, .red, .green, .yellow, .blue, .magenta, .cyan, .white, .brightBlack, .brightRed, .brightGreen,
            .brightYellow, .brightBlue, .brightMagenta, .brightCyan, .brightWhite,
        ]
        switch random.number(0...9) {
        case 0...3: return nil
        case 4...7: return random.pick(named)
        case 8: return .palette(UInt8(random.number(0...255)))
        default:
            return .custom(
                r: UInt8(random.number(0...255)),
                g: UInt8(random.number(0...255)),
                b: UInt8(random.number(0...255))
            )
        }
    }

    var text: ConsoleText {
        ConsoleText(fragments: zip(texts, styles).map { ConsoleTextFragment(string: $0, style: $1) })
    }

    var shown: String {
        """
        words \(words.debugDescription)
        names \(names) shorts \(shorts.map { $0.map(String.init) ?? "-" }) signature \(order) executable \(executable)
        helps \(helps.debugDescription)
        texts \(texts.debugDescription)
        styles \(styles)
        answers \(answers) width \(width) tick \(tick) progress \(progress) default \(isDefault) autocomplete \(isAutocompleting)
        """
    }

    static let causes: [(name: String, without: (Session) -> Session)] = [
        (
            "a combining mark on a quote or bracket in a completion script",
            { session in
                var session = session
                session.helps = session.helps.map { $0.replacingOccurrences(of: "['\"`()\\[\\]{}\\n]\u{301}+", with: "'", options: .regularExpression) }
                return session
            }
        )
    ]
}
