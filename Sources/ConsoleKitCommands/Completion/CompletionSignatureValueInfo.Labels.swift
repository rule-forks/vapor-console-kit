extension CompletionSignatureValueInfo {
    struct Labels {
        let long: String

        let short: String?

        init(name: String, short: Character?) {
            self.long = "--\(name)"
            self.short = short.map { "-\($0)" }
        }
    }
}

extension CompletionSignatureValueInfo.Labels {
    var values: [String] {
        [long] + (short.map { [$0] } ?? [])
    }
}
