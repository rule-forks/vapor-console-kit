public struct CompletionAction: Sendable {
    public let expressions: [Shell: String]

    public init(_ expressions: [Shell: String] = [:]) {
        self.expressions = expressions
    }
}

extension CompletionAction {
    public subscript(shell: Shell) -> String? {
        expressions[shell]
    }
}

extension CompletionAction: ExpressibleByDictionaryLiteral {
    public init(dictionaryLiteral elements: (Shell, String)...) {
        self.init([Shell: String](uniqueKeysWithValues: elements))
    }
}

extension CompletionAction {
    public static var `default`: CompletionAction { [:] }

    public static func files(withExtensions extensions: [String] = []) -> CompletionAction {
        guard !extensions.isEmpty else {
            return [
                .bash: #"if declare -F _filedir >/dev/null; then _filedir; else COMPREPLY+=( $(compgen -f -- "$cur") ); fi"#,
                .zsh: "_files",
            ]
        }
        let matches = extensions.map { #"$(compgen -f -X '!*.\#($0)' -- "$cur")"# }.joined(separator: "; ")
        let pattern = "(\(extensions.joined(separator: "|")))"
        return [
            .bash:
                "if declare -F _filedir >/dev/null; then _filedir '@\(pattern)'; else COMPREPLY+=( \(matches) ); fi",
            .zsh: "_files -g '*.\(pattern)'",
        ]
    }

    public static func directories() -> CompletionAction {
        [
            .bash:
                #"if declare -F _filedir >/dev/null; then _filedir -d; else COMPREPLY+=( compgen -d -- "$cur" ); fi"#,
            .zsh: "_files -/",
        ]
    }

    public static func values(_ values: [String]) -> CompletionAction {
        [
            .bash: #"COMPREPLY+=( $(compgen -W "\#(values.joined(separator: " "))" -- "$cur") )"#,
            .zsh: "{_values '' \(values.map { "'\($0)'" }.joined(separator: " "))}",
        ]
    }

    public static func values<C: CaseIterable & LosslessStringConvertible>(of type: C.Type) -> CompletionAction {
        .values(C.allCases.map(\.description))
    }
}
