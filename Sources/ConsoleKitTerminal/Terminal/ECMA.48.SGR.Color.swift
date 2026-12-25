import ECMA_48

extension ECMA.`48`.SGR.Color {
    init(_ color: ConsoleColor) {
        self =
            switch color {
            case .black: .palette(.black)
            case .red: .palette(.red)
            case .green: .palette(.green)
            case .yellow: .palette(.yellow)
            case .blue: .palette(.blue)
            case .magenta: .palette(.magenta)
            case .cyan: .palette(.cyan)
            case .white: .palette(.white)
            case .brightBlack: .palette(.brightBlack)
            case .brightRed: .palette(.brightRed)
            case .brightGreen: .palette(.brightGreen)
            case .brightYellow: .palette(.brightYellow)
            case .brightBlue: .palette(.brightBlue)
            case .brightMagenta: .palette(.brightMagenta)
            case .brightCyan: .palette(.brightCyan)
            case .brightWhite: .palette(.brightWhite)
            case .palette(let index): .extended(index)
            case .custom(let red, let green, let blue): .rgb(r: red, g: green, b: blue)
            }
    }
}
