public struct CustomActivity: ActivityIndicatorType {
    public let frames: [ConsoleText]

    public let success: String

    public let failure: String

    public init(frames: [ConsoleText], success: String = "[Done]", failure: String = "[Failed]") {
        self.frames = frames.isEmpty ? ["".consoleText(color: .cyan)] : frames
        self.success = success
        self.failure = failure
    }

    public init(
        frames: [String],
        success: String = "[Done]",
        failure: String = "[Failed]",
        color: ConsoleColor = .cyan
    ) {
        self.init(frames: frames.map { $0.consoleText(color: color) }, success: success, failure: failure)
    }
}

extension CustomActivity {
    public func outputActivityIndicator(to console: any Console, state: ActivityIndicatorState) {
        let text =
            switch state {
            case .ready: frames[0]
            case .active(let tick): frames[Int(tick) % frames.count]
            case .success: success.consoleText(.success)
            case .failure: failure.consoleText(.error)
            }
        console.output(text)
    }
}

extension Console {
    public func customActivity(
        frames: [String],
        success: String = "[Done]",
        failure: String = "[Failed]",
        color: ConsoleColor = .cyan
    ) -> ActivityIndicator<CustomActivity> {
        CustomActivity(frames: frames, success: success, failure: failure, color: color).newActivity(for: self)
    }

    public func customActivity(
        frames: [ConsoleText],
        success: String = "[Done]",
        failure: String = "[Failed]"
    ) -> ActivityIndicator<CustomActivity> {
        CustomActivity(frames: frames, success: success, failure: failure).newActivity(for: self)
    }
}
