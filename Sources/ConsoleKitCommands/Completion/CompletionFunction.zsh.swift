extension CompletionFunction {
    var zsh: String {
        var lines = ["\(name)() {", "    arguments=("] + arguments.map(Self.zsh)
        if !subcommands.isEmpty {
            lines += ["        '(-): :->command'", "        '(-)*:: :->arg'"]
        }
        lines += ["    )", "    _arguments -C $arguments && return"]
        if !subcommands.isEmpty {
            lines += ["    case $state in", "        command)", "            local subcommands"]
            lines.append("            subcommands=(")
            lines += subcommands.map { "                \"\($0.name):\(Self.escaped($0.help))\"" }
            lines += ["            )", "            _describe \"subcommand\" subcommands", "            ;;"]
            lines += ["        arg)", "            case ${words[1]} in"]
            lines += subcommands.map { "                \($0.name)) \(name)_\($0.name) ;;" }
            lines += ["            esac", "            ;;", "    esac"]
        }
        return lines.joined(separator: "\n") + "\n}\n"
    }

    private static func zsh(_ argument: CompletionSignatureValueInfo) -> String {
        let help = escaped(argument.help)
        guard let labels = argument.labels else {
            return "        \":\(help):\(argument.action?[.zsh] ?? " ")\""
        }
        let names = labels.short.map { "(\(labels.long) \($0))\"{\(labels.long),\($0)}\"" } ?? labels.long
        let action = argument.action.map { ": :\($0[.zsh] ?? " ")" } ?? ""
        return "        \"\(names)[\(help)]\(action)\""
    }

    private static func escaped(_ text: String) -> String {
        var escaped: [UInt8] = []
        for unit in text.utf8 {
            switch unit {
            case UInt8(ascii: "'"), UInt8(ascii: "\""), UInt8(ascii: "`"), UInt8(ascii: "("), UInt8(ascii: ")"),
                UInt8(ascii: "{"), UInt8(ascii: "}"), UInt8(ascii: "["), UInt8(ascii: "]"):
                escaped += [UInt8(ascii: "\\"), unit]

            case UInt8(ascii: "\n"):
                escaped.append(UInt8(ascii: " "))

            default:
                escaped.append(unit)
            }
        }
        return String(decoding: escaped, as: UTF8.self)
    }
}
