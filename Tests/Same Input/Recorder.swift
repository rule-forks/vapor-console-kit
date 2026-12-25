import ConsoleKit

final class Recorder: Console, @unchecked Sendable {
    var written: [String] = []
    var answers: [String]
    var userInfo: [AnySendableHashable: any Sendable] = [:]
    let size: (width: Int, height: Int)

    init(answers: [String] = [], width: Int = 0) {
        self.answers = answers
        self.size = (width, 24)
    }

    func input(isSecure: Bool) -> String {
        guard !answers.isEmpty else {
            answers = ["1"]
            return "y"
        }
        return answers.removeFirst()
    }

    func output(_ text: ConsoleText, newLine: Bool) {
        written.append(text.map { "\($0.string.debugDescription)\($0.style)" }.joined(separator: "+") + (newLine ? "." : ""))
    }

    func clear(_ type: ConsoleClear) { written.append("clear \(type)") }

    func report(error: String, newLine: Bool) { written.append("report \(error) \(newLine)") }

    var shown: String { written.joined(separator: "\n") }
}
