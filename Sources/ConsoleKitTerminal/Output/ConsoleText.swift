public struct ConsoleText: Sendable {
    public var fragments: [ConsoleTextFragment]

    public init(fragments: [ConsoleTextFragment]) {
        self.fragments = fragments
    }
}

extension ConsoleText {
    public static let newLine: ConsoleText = "\n"
}

public func + (lhs: ConsoleText, rhs: ConsoleText) -> ConsoleText {
    ConsoleText(fragments: lhs.fragments + rhs.fragments)
}

public func += (lhs: inout ConsoleText, rhs: ConsoleText) {
    lhs.fragments += rhs.fragments
}

extension ConsoleText: RandomAccessCollection {
    public var startIndex: Int { fragments.startIndex }

    public var endIndex: Int { fragments.endIndex }

    public func index(after i: Int) -> Int { i + 1 }

    public subscript(position: Int) -> ConsoleTextFragment { fragments[position] }
}

extension ConsoleText: CustomStringConvertible {
    public var description: String {
        var text = ""
        for fragment in fragments {
            text += fragment.string
        }
        return text
    }
}

extension ConsoleText: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: ConsoleTextFragment...) {
        self.init(fragments: elements)
    }
}

extension ConsoleText: ExpressibleByStringInterpolation {
    public init(stringLiteral string: String) {
        self.init(fragments: string.isEmpty ? [] : [ConsoleTextFragment(string: string)])
    }

    public init(stringInterpolation: StringInterpolation) {
        self.init(fragments: stringInterpolation.fragments)
    }
}

extension String {
    public func consoleText(_ style: ConsoleStyle = .plain) -> ConsoleText {
        [ConsoleTextFragment(string: self, style: style)]
    }

    public func consoleText(
        color: ConsoleColor? = nil,
        background: ConsoleColor? = nil,
        isBold: Bool = false
    ) -> ConsoleText {
        consoleText(ConsoleStyle(color: color, background: background, isBold: isBold))
    }
}

extension ConsoleText {
    func terminalStylize() -> String {
        var styled = ""
        for fragment in fragments {
            styled += fragment.string.terminalStylize(fragment.style)
        }
        return styled
    }

    func lines(width: Int) -> Int {
        var lines = 0
        for fragment in fragments {
            lines -= 1
            for line in fragment.string.split(separator: "\n", omittingEmptySubsequences: false) {
                lines += 1
                let count = line.count
                if width > 0, count > width {
                    lines += count / width + 1
                }
            }
        }
        return lines
    }
}
