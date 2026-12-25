public enum ConsoleColor: Sendable {
    case black

    case red

    case green

    case yellow

    case blue

    case magenta

    case cyan

    case white

    case brightBlack

    case brightRed

    case brightGreen

    case brightYellow

    case brightBlue

    case brightMagenta

    case brightCyan

    case brightWhite

    case palette(UInt8)

    case custom(r: UInt8, g: UInt8, b: UInt8)
}
