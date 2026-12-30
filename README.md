# vapor-console-kit

A fork of [vapor/console-kit](https://github.com/vapor/console-kit) 4.16.2: its API over rule.codes' packages. Not affiliated with vapor.

The original is the work of vapor, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Vapor's [console-kit](https://github.com/vapor/console-kit) 4.16.2, the version that Vapor 4 uses, over rule.codes' [console](https://github.com/rule-codes/console).

Code that is written against console-kit builds against this package when its manifest changes the lines below. The modules are still `ConsoleKit`, `ConsoleKitTerminal` and `ConsoleKitCommands`, and console-kit's own tests pass against it, unchanged. Vapor 5 takes console-kit 5, which has another API: this fork does not replace that.

| console-kit's name | What gives it here |
|---|---|
| `ConsoleStyle` and `ConsoleColor` in a terminal, `Terminal.clear` | `Console.Style` of rule.codes' console and the control sequences of [ecma-48](https://github.com/rule-codes/ecma-48) |
| `Terminal.size`, `supportsANSICommands` on Linux and Windows, flushing and standard error | rule.codes' console, [terminal](https://github.com/rule-codes/terminal) and [kernel](https://github.com/rule-codes/kernel), without calls to the C library |
| `Argument`, `Option`, `Flag`, `ActivityIndicator` and `Terminal.userInfo`, which any thread may use | `Lock` of rule.codes' [lock](https://github.com/rule-codes/lock). console-kit takes swift-nio for this, which is no longer needed |
| The suggestions for an unknown command | the edit distance of rule.codes' [cardinal](https://github.com/rule-codes/cardinal) |
| `ConsoleLogger` and its fragments | console-kit's rules, over the fork of [swift-log](https://github.com/rule-forks/swift-log) |
| How arguments are read, the help text and the completion scripts | console-kit's rules, written again: `--name=value` and joined short flags are refused, values are taken in the order of the signature, and a completion action is shell code. rule.codes' [command](https://github.com/rule-codes/command) reads another grammar, which console-kit's tests forbid |
| `ask`, `confirm`, `choose` and the activity bars | console-kit's rules: they work on any type that conforms to `Console`, where rule.codes' questions and progress write to a terminal themselves |
| A hidden answer | on Apple's platforms the system's `readpassphrase`, on Linux console-kit's own reader of `/dev/tty` |

```swift
// Vapor's package
.package(url: "https://github.com/vapor/console-kit.git", from: "4.16.2")
.product(name: "ConsoleKit", package: "console-kit")

// This fork
.package(url: "https://github.com/rule-forks/vapor-console-kit", branch: "main")
.product(name: "ConsoleKit", package: "vapor-console-kit")
```

A target that also names swift-log takes the fork of it that this package takes:

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-log.git", from: "1.11.0")
.product(name: "Logging", package: "swift-log")

// Its fork
.package(url: "https://github.com/rule-forks/swift-log", branch: "main")
.product(name: "Logging", package: "swift-log")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes the original, as Vapor 4 does, the root package names both forks as above and also sets mirrors, and SwiftPM fetches the forks in their place. SwiftPM reads the address with `.git` at its end as another one; these lines cover both:

```sh
swift package config set-mirror --original https://github.com/vapor/console-kit --mirror https://github.com/rule-forks/vapor-console-kit
swift package config set-mirror --original https://github.com/vapor/console-kit.git --mirror https://github.com/rule-forks/vapor-console-kit
swift package config set-mirror --original https://github.com/apple/swift-log --mirror https://github.com/rule-forks/swift-log
swift package config set-mirror --original https://github.com/apple/swift-log.git --mirror https://github.com/rule-forks/swift-log
```

An app of Vapor 4.122.4 with a command of its own proved these lines on Linux with Swift 6.4.4 on 25 December 2026: it builds, runs its command and serves.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27, and not for Android, Musl or WebAssembly, which console-kit has code for. On Windows, a hidden answer and the log's time come from console-kit's own calls to the C runtime and the Windows API. The terminal's size and whether it takes colour come from rule.codes' kernel there, and differ from console-kit: the size is that of the console's window, as on Linux it is the terminal's, and `(0, 0)` without a console, where console-kit gives the size of the screen buffer, whose height counts the lines scrolled back; and only a console takes colour, where console-kit also counts another character device, such as `NUL`. No rule.codes package depends on this one.

`rule codes fork input` gives both packages the same input, made from a seed by `Tests/Same Input`: command lines, signatures, help, completion scripts, styled text, questions, activity bars and log lines. The one difference it finds is listed below. console-kit's three example programs are not here; they are no part of its products.

## What differs from console-kit 4.16.2

- input `a combining mark on a quote or bracket in a completion script`: in a help text, a quote or bracket that carries a combining mark is escaped here as every other one is. console-kit leaves it as it is, and a shell reads that quote as the end of the text.

## Notice

The names, the tests and the code that comes from console-kit are Qutheory, LLC's, under the MIT licence in `LICENSE-MIT`.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
