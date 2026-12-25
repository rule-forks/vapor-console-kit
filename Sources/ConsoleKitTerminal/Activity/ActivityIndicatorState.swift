public enum ActivityIndicatorState: Sendable {
    case ready

    case active(tick: UInt)

    case success

    case failure
}
