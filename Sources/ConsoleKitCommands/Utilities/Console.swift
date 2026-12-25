import ConsoleKitTerminal

extension Console {
    func outputHelpList(_ title: String, of values: [any AnySignatureValue], style: ConsoleStyle, padding: Int) {
        guard !values.isEmpty else { return }
        print()
        output(title.consoleText(.info))
        for value in values {
            outputHelpListItem(name: value.name, help: value.help, style: style, padding: padding)
        }
    }

    func outputHelpListItem(name: String, help: String, style: ConsoleStyle, padding: Int) {
        output((String(repeating: " ", count: padding - name.count) + name).consoleText(style), newLine: false)
        let lines = help.split(separator: "\n")
        guard let first = lines.first else {
            print(" n/a")
            return
        }
        print(" \(first)")
        for line in lines.dropFirst() {
            print("\(String(repeating: " ", count: padding)) \(line)")
        }
    }
}
