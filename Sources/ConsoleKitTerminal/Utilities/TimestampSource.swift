public import Foundation

public protocol TimestampSource: Sendable {
    func now() -> tm
}
