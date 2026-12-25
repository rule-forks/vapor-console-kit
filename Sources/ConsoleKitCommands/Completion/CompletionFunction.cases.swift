extension CompletionFunction {
    var bash: String {
        let depth = input.executablePath.count
        let words = arguments.flatMap { $0.labels?.values ?? [] } + subcommands.map(\.name)
        var body: [String] = []
        if depth == 1 {
            body += [
                "    local cur prev",
                #"    cur="${COMP_WORDS[COMP_CWORD]}""#,
                #"    prev="${COMP_WORDS[COMP_CWORD-1]}""#,
                "    COMPREPLY=()",
            ]
        }
        body += Self.cases(
            of: "$prev",
            depth: depth,
            arguments.compactMap { argument in argument.labels.map { Self.bash($0, argument.action) } }
        )
        if !subcommands.isEmpty {
            body += Self.cases(
                of: "${COMP_WORDS[\(depth)]}",
                depth: depth,
                subcommands.map { Self.bash($0.name, "\(name)_\($0.name)") }
            )
        }
        body.append(#"    COMPREPLY=( $(compgen -W "\#(words.joined(separator: " "))" -- "$cur") )"#)
        body += arguments.filter { $0.labels == nil }.compactMap { $0.action?[.bash] }.map { "    \($0)" }
        return "function \(name)() { \n\(body.joined(separator: "\n"))\n}\n"
    }

    private static func cases(of word: String, depth: Int, _ patterns: [String]) -> [String] {
        ["    if [[ \"$COMP_CWORD\" -ne \(depth) ]]; then", "        case \(word) in"] + patterns
            + ["        esac", "    fi"]
    }

    private static func bash(_ labels: CompletionSignatureValueInfo.Labels, _ action: CompletionAction?) -> String {
        let pattern = labels.values.joined(separator: "|")
        guard let action else { return "            \(pattern)) ;;" }
        guard let expression = action[.bash] else { return "            \(pattern)) return ;;" }
        return bash(pattern, expression)
    }

    private static func bash(_ pattern: String, _ expression: String) -> String {
        """
                    \(pattern))
                        \(expression)
                        return
                        ;;
        """
    }
}
