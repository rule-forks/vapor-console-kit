@available(*, deprecated, message: "Subsumed by `CommandError`")
public struct ConsoleError: Error {
    public let identifier: String

    public let reason: String
}
