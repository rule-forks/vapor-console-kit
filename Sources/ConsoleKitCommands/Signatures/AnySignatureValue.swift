protocol AnySignatureValue: AnyObject, Sendable {
    var help: String { get }

    var name: String { get }

    func load(from input: inout CommandInput) throws

    var completionInfo: CompletionSignatureValueInfo { get }
}
