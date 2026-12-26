import Dispatch
import Lock

public final class ActivityIndicator<A>: Sendable where A: ActivityIndicatorType {
    // SAFETY: the caller sets the activity while the queue of the timer draws it.
    private let current: Lock<A>

    private let console: any Console

    private let timer: Timer

    private let stopGroup: DispatchGroup

    init(activity: A, console: any Console, targetQueue: DispatchQueue? = nil) {
        self.current = Lock(activity)
        self.console = console
        let queue = DispatchQueue(label: "codes.vapor.consolekit.activityindicator", target: targetQueue)
        self.timer = Timer(source: DispatchSource.makeTimerSource(flags: [], queue: queue))
        self.stopGroup = DispatchGroup()
        timer.source.activate()
    }
}

extension ActivityIndicator {
    public var activity: A {
        get { current.withLock { $0 } }
        set { current.withLock { $0 = newValue } }
    }

    public func start(refreshRate: Int = 40) {
        guard console.supportsANSICommands else {
            activity.outputActivityIndicator(to: console, state: .ready)
            return
        }

        timer.source.schedule(deadline: .now(), repeating: .milliseconds(refreshRate), leeway: .milliseconds(10))
        var tick: UInt = 0
        timer.source.setEventHandler { [unowned self] in
            if tick > 0 {
                console.popEphemeral()
            }
            tick &+= 1
            console.pushEphemeral()
            activity.outputActivityIndicator(to: console, state: .active(tick: tick))
        }
        stopGroup.enter()
        timer.source.setCancelHandler { [unowned self] in
            if tick > 0 {
                console.popEphemeral()
            }
            stopGroup.leave()
        }
    }

    public func fail() {
        stop()
        activity.outputActivityIndicator(to: console, state: .failure)
    }

    public func succeed() {
        stop()
        activity.outputActivityIndicator(to: console, state: .success)
    }

    private func stop() {
        timer.source.cancel()
        stopGroup.wait()
        timer.source.setEventHandler {}
        timer.source.setCancelHandler {}
    }
}

// SAFETY: never set again, and a dispatch source takes calls from every thread; Dispatch says so on Apple platforms alone.
private struct Timer: @unchecked Sendable {
    let source: any DispatchSourceTimer
}
