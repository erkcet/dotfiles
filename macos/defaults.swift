// Optional macOS integration. Run with no flags to inspect the current handlers.
// The Ghostty setting and the Finder .command association are independent.
import AppKit
import UniformTypeIdentifiers

let workspace = NSWorkspace.shared
let ghostty = URL(fileURLWithPath: "/Applications/Ghostty.app")
guard let command = UTType(filenameExtension: "command"),
      command.identifier == "com.apple.terminal.shell-script",
      Bundle(url: ghostty)?.bundleIdentifier == "com.mitchellh.ghostty" else {
    print("Install Ghostty in /Applications and check the .command file type.")
    exit(1)
}

let types: [UTType] = [.unixExecutable, command]
func handler(_ type: UTType) -> String {
    let app = LSCopyDefaultApplicationURLForContentType(
        type.identifier as CFString, .all, nil
    )?.takeRetainedValue() as URL?
    return app?.path ?? "unset"
}

for type in types { print(type.identifier, handler(type)) }
guard CommandLine.arguments.dropFirst().elementsEqual(["--apply"]) else {
    print("Pass --apply to make Ghostty the default for both types.")
    exit(0)
}

// Wait for one macOS confirmation at a time. A rejected change stops the sequence.
func register(_ remaining: ArraySlice<UTType>) {
    guard let type = remaining.first else {
        print("Both associations point to Ghostty.")
        exit(0)
    }
    if handler(type) == ghostty.path {
        register(remaining.dropFirst())
        return
    }
    workspace.setDefaultApplication(at: ghostty, toOpen: type) { error in
        if let error = error {
            print(type.identifier, error.localizedDescription)
            exit(1)
        }
        guard handler(type) == ghostty.path else {
            print("Check the default application for", type.identifier)
            exit(1)
        }
        register(remaining.dropFirst())
    }
}
register(types[...])
RunLoop.main.run()
