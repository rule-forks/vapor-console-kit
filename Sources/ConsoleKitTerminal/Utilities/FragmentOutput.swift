public struct FragmentOutput {
    public var text = ConsoleText()

    public var needsSeparator = false

    public init() {}
}

extension FragmentOutput {
    public static func += (lhs: inout FragmentOutput, rhs: ConsoleText) {
        lhs.text += rhs
    }
}
