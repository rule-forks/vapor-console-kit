import Console
import ECMA_48

extension Console::Console.Style {
    init(_ style: ConsoleStyle) {
        self.init(
            foreground: style.color.map(ECMA.`48`.SGR.Color.init),
            background: style.background.map(ECMA.`48`.SGR.Color.init),
            attributes: style.isBold ? [.reset, .bold] : [.reset]
        )
    }
}
