// SAFETY: the initializer takes only a `Sendable` value, which `AnyHashable` does not say of what it holds.
public struct AnySendableHashable: @unchecked Sendable, Hashable, ExpressibleByStringLiteral {
    @usableFromInline
    let wrappedValue: AnyHashable

    @inlinable
    public init(_ wrappedValue: some Hashable & Sendable) {
        self.wrappedValue = AnyHashable(wrappedValue)
    }

    @inlinable
    public init(stringLiteral value: String) {
        self.init(value)
    }
}

extension AnySendableHashable: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    @inlinable public var description: String { wrappedValue.description }

    @inlinable public var debugDescription: String { wrappedValue.debugDescription }

    @inlinable public var customMirror: Mirror { wrappedValue.customMirror }
}

extension Dictionary where Key == AnySendableHashable {
    public subscript(key: some Hashable & Sendable) -> Value? {
        @inlinable get { self[AnySendableHashable(key)] }
        @inlinable set { self[AnySendableHashable(key)] = newValue }
    }
}
