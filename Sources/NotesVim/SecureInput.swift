import AppKit
import Carbon.HIToolbox
import IOKit

/// Secure Input (Secure Event Input) is what password fields turn on so no other app can read
/// what is typed. While any app has it on, macOS delivers no key events to event taps at all,
/// NotesVim's included: every key goes straight to Notes. Apps are supposed to turn it off
/// again as soon as their password field loses focus, but some (browsers in particular)
/// sometimes forget, and then it stays on until that app is quit.
enum SecureInput {
    /// True while some app, NotesVim or any other, has Secure Input on.
    static var isOn: Bool { IsSecureEventInputEnabled() }

    /// The app holding Secure Input, as the window server records it for this login session.
    /// Nil when nobody holds it or the app cannot be determined.
    static func owner() -> NSRunningApplication? {
        let root = IORegistryGetRootEntry(kIOMainPortDefault)
        defer { IOObjectRelease(root) }
        guard let users = IORegistryEntryCreateCFProperty(root, "IOConsoleUsers" as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? [[String: Any]],
            let session = users.first(where: { ($0["kCGSSessionUserIDKey"] as? NSNumber)?.uint32Value == getuid() }),
            let pid = (session["kCGSSessionSecureInputPID"] as? NSNumber)?.int32Value, pid > 0 else { return nil }
        return NSRunningApplication(processIdentifier: pid)
    }
}
