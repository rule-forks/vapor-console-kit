extension Console {
    public func choose<T>(_ prompt: ConsoleText, from array: [T]) -> T
    where T: CustomStringConvertible {
        choose(prompt, from: array) { $0.description.consoleText() }
    }

    public func choose<T>(_ prompt: ConsoleText, from array: [T], display: (T) -> ConsoleText) -> T {
        output(prompt)
        for (number, item) in zip(1..., array) {
            output("\(number): ".consoleText(.info), newLine: false)
            output(display(item))
        }

        while true {
            output("> ".consoleText(.info), newLine: false)
            guard let number = Int(input()), (1...array.count).contains(number) else {
                clear(.line)
                continue
            }
            clear(lines: array.count + 2)
            return array[number - 1]
        }
    }
}
