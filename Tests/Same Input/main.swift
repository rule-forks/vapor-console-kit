import ConsoleKit
import Foundation

let folder = NSTemporaryDirectory() + "same-input-files"
try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
guard FileManager.default.changeCurrentDirectoryPath(folder) else { fatalError("No folder for the files an input writes.") }

Same(
    make: Session.init,
    show: \.shown,
    causes: Session.causes,
    operations: [
        ("run a command", { try Running.run($0) }),
        ("run a command that waits", { session in try waited { try await Running.runAsync(session) } }),
        ("print help and names", { try Running.help($0) }),
        ("write completion scripts", { try Running.scripts($0) }),
        ("explain an unknown command", { Running.unknown($0) }),
        ("write to a terminal", { Writing.terminal($0) }),
        ("write to standard error", { Writing.report($0) }),
        ("ask questions", { Writing.questions($0) }),
        ("draw activities", { Writing.activities($0) }),
        ("log", { Writing.log($0) }),
    ]
).run()
