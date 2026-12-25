struct GlobalSignature: CommandSignature {
    @Flag(name: "no", short: "n", help: "Automatically answers no to all confirmations")
    var no: Bool

    @Flag(name: "yes", short: "y", help: "Automatically answers yes to all confirmations")
    var yes: Bool

    @Flag(name: "help", short: "h", help: "Displays instructions for the supplied command")
    var help: Bool

    @Flag(name: "autocomplete", help: "Produces output for bash autocomplete")
    var autocomplete: Bool
}
