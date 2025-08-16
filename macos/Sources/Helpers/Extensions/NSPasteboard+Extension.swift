import AppKit
import LumixKit

extension NSPasteboard {
    /// The pasteboard to used for Lumix selection.
    static var lumixSelection: NSPasteboard = {
        NSPasteboard(name: .init("com.mitchellh.lumix.selection"))
    }()

    /// Gets the contents of the pasteboard as a string following a specific set of semantics.
    /// Does these things in order:
    /// - Tries to get the absolute filesystem path of the file in the pasteboard if there is one and ensures the file path is properly escaped.
    /// - Tries to get any string from the pasteboard.
    /// If all of the above fail, returns None.
    func getOpinionatedStringContents() -> String? {
        if let urls = readObjects(forClasses: [NSURL.self]) as? [URL],
           urls.count > 0 {
            return urls
                .map { $0.isFileURL ? Lumix.Shell.escape($0.path) : $0.absoluteString }
                .joined(separator: " ")
        }

        return self.string(forType: .string)
    }

    /// The pasteboard for the Lumix enum type.
    static func lumix(_ clipboard: lumix_clipboard_e) -> NSPasteboard? {
        switch (clipboard) {
        case LUMIX_CLIPBOARD_STANDARD:
            return Self.general

        case LUMIX_CLIPBOARD_SELECTION:
            return Self.lumixSelection

        default:
            return nil
        }
    }
}
