import os
import SwiftUI
import LumixKit

struct Lumix {
    // The primary logger used by the LumixKit libraries.
    static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier!,
        category: "lumix"
    )

    // All the notifications that will be emitted will be put here.
    struct Notification {}

    // The user notification category identifier
    static let userNotificationCategory = "com.mitchellh.lumix.userNotification"

    // The user notification "Show" action
    static let userNotificationActionShow = "com.mitchellh.lumix.userNotification.Show"
}

// MARK: C Extensions

/// A command is fully self-contained so it is Sendable.
extension lumix_command_s: @unchecked @retroactive Sendable {}

/// A surface is sendable because it is just a reference type. Using the surface in parameters
/// may be unsafe but the value itself is safe to send across threads.
extension lumix_surface_t: @unchecked @retroactive Sendable {}

// MARK: Build Info

extension Lumix {
    struct Info {
        var mode: lumix_build_mode_e
        var version: String
    }

    static var info: Info {
        let raw = lumix_info()
        let version = NSString(
            bytes: raw.version,
            length: Int(raw.version_len),
            encoding: NSUTF8StringEncoding
        ) ?? "unknown"

        return Info(mode: raw.build_mode, version: String(version))
    }
}

// MARK: General Helpers

extension Lumix {
    enum LaunchSource: String {
        case cli
        case app
        case zig_run
    }
    
    /// Returns the mechanism that launched the app. This is based on an env var so
    /// its up to the env var being set in the correct circumstance.
    static var launchSource: LaunchSource {
        guard let envValue = ProcessInfo.processInfo.environment["LUMIX_MAC_LAUNCH_SOURCE"] else {
            // We default to the CLI because the app bundle always sets the
            // source. If its unset we assume we're in a CLI environment.
            return .cli
        }
        
        // If the env var is set but its unknown then we default back to the app.
        return LaunchSource(rawValue: envValue) ?? .app
    }
}

// MARK: Swift Types for C Types

extension Lumix {
    class AllocatedString {
        private let cString: lumix_string_s
        
        init(_ c: lumix_string_s) {
            self.cString = c
        }
        
        var string: String {
            guard let ptr = cString.ptr else { return "" }
            let data = Data(bytes: ptr, count: Int(cString.len))
            return String(data: data, encoding: .utf8) ?? ""
        }
        
        deinit {
            lumix_string_free(cString)
        }
    }
}

extension Lumix {
    enum SetFloatWIndow {
        case on
        case off
        case toggle

        static func from(_ c: lumix_action_float_window_e) -> Self? {
            switch (c) {
            case LUMIX_FLOAT_WINDOW_ON:
                return .on

            case LUMIX_FLOAT_WINDOW_OFF:
                return .off

            case LUMIX_FLOAT_WINDOW_TOGGLE:
                return .toggle

            default:
                return nil
            }
        }
    }

    enum SetSecureInput {
        case on
        case off
        case toggle

        static func from(_ c: lumix_action_secure_input_e) -> Self? {
            switch (c) {
            case LUMIX_SECURE_INPUT_ON:
                return .on

            case LUMIX_SECURE_INPUT_OFF:
                return .off

            case LUMIX_SECURE_INPUT_TOGGLE:
                return .toggle

            default:
                return nil
            }
        }
    }

    /// An enum that is used for the directions that a split focus event can change.
    enum SplitFocusDirection {
        case previous, next, up, down, left, right

        /// Initialize from a Lumix API enum.
        static func from(direction: lumix_action_goto_split_e) -> Self? {
            switch (direction) {
            case LUMIX_GOTO_SPLIT_PREVIOUS:
                return .previous

            case LUMIX_GOTO_SPLIT_NEXT:
                return .next

            case LUMIX_GOTO_SPLIT_UP:
                return .up

            case LUMIX_GOTO_SPLIT_DOWN:
                return .down

            case LUMIX_GOTO_SPLIT_LEFT:
                return .left

            case LUMIX_GOTO_SPLIT_RIGHT:
                return .right

            default:
                return nil
            }
        }

        func toNative() -> lumix_action_goto_split_e {
            switch (self) {
            case .previous:
                return LUMIX_GOTO_SPLIT_PREVIOUS

            case .next:
                return LUMIX_GOTO_SPLIT_NEXT

            case .up:
                return LUMIX_GOTO_SPLIT_UP

            case .down:
                return LUMIX_GOTO_SPLIT_DOWN

            case .left:
                return LUMIX_GOTO_SPLIT_LEFT

            case .right:
                return LUMIX_GOTO_SPLIT_RIGHT
            }
        }
    }

    /// Enum used for resizing splits. This is the direction the split divider will move.
    enum SplitResizeDirection {
        case up, down, left, right

        static func from(direction: lumix_action_resize_split_direction_e) -> Self? {
            switch (direction) {
            case LUMIX_RESIZE_SPLIT_UP:
                return .up;
            case LUMIX_RESIZE_SPLIT_DOWN:
                return .down;
            case LUMIX_RESIZE_SPLIT_LEFT:
                return .left;
            case LUMIX_RESIZE_SPLIT_RIGHT:
                return .right;
            default:
                return nil
            }
        }

        func toNative() -> lumix_action_resize_split_direction_e {
            switch (self) {
            case .up:
                return LUMIX_RESIZE_SPLIT_UP;
            case .down:
                return LUMIX_RESIZE_SPLIT_DOWN;
            case .left:
                return LUMIX_RESIZE_SPLIT_LEFT;
            case .right:
                return LUMIX_RESIZE_SPLIT_RIGHT;
            }
        }
    }

    /// The type of a clipboard request
    enum ClipboardRequest {
        /// A direct paste of clipboard contents
        case paste

        /// An application is attempting to read from the clipboard using OSC 52
        case osc_52_read

        /// An application is attempting to write to the clipboard using OSC 52
        case osc_52_write(OSPasteboard?)

        /// The text to show in the clipboard confirmation prompt for a given request type
        func text() -> String {
            switch (self) {
            case .paste:
                return """
                Pasting this text to the terminal may be dangerous as it looks like some commands may be executed.
                """
            case .osc_52_read:
                return """
                An application is attempting to read from the clipboard.
                The current clipboard contents are shown below.
                """
            case .osc_52_write:
                return """
                An application is attempting to write to the clipboard.
                The content to write is shown below.
                """
            }
        }

        static func from(request: lumix_clipboard_request_e) -> ClipboardRequest? {
            switch (request) {
            case LUMIX_CLIPBOARD_REQUEST_PASTE:
                return .paste
            case LUMIX_CLIPBOARD_REQUEST_OSC_52_READ:
                return .osc_52_read
            case LUMIX_CLIPBOARD_REQUEST_OSC_52_WRITE:
                return .osc_52_write(nil)
            default:
                return nil
            }
        }
    }

    /// macos-icon
    enum MacOSIcon: String {
        case official
        case blueprint
        case chalkboard
        case glass
        case holographic
        case microchip
        case paper
        case retro
        case xray
        case customStyle = "custom-style"
    }

    /// macos-icon-frame
    enum MacOSIconFrame: String {
        case aluminum
        case beige
        case plastic
        case chrome
    }

    /// Enum for the macos-window-buttons config option
    enum MacOSWindowButtons: String {
        case visible
        case hidden
    }

    /// Enum for the macos-titlebar-proxy-icon config option
    enum MacOSTitlebarProxyIcon: String {
        case visible
        case hidden
    }

    /// Enum for auto-update-channel config option
    enum AutoUpdateChannel: String {
        case tip
        case stable
    }
}

// MARK: Surface Notification

extension Notification.Name {
    /// Configuration change. If the object is nil then it is app-wide. Otherwise its surface-specific.
    static let lumixConfigDidChange = Notification.Name("com.mitchellh.lumix.configDidChange")
    static let LumixConfigChangeKey = lumixConfigDidChange.rawValue

    /// Color change. Object is the surface changing.
    static let lumixColorDidChange = Notification.Name("com.mitchellh.lumix.lumixColorDidChange")
    static let LumixColorChangeKey = lumixColorDidChange.rawValue

    /// Goto tab. Has tab index in the userinfo.
    static let lumixMoveTab = Notification.Name("com.mitchellh.lumix.moveTab")
    static let LumixMoveTabKey = lumixMoveTab.rawValue

    /// Close tab
    static let lumixCloseTab = Notification.Name("com.mitchellh.lumix.closeTab")

    /// Close window
    static let lumixCloseWindow = Notification.Name("com.mitchellh.lumix.closeWindow")

    /// Resize the window to a default size.
    static let lumixResetWindowSize = Notification.Name("com.mitchellh.lumix.resetWindowSize")

    /// Ring the bell
    static let lumixBellDidRing = Notification.Name("com.mitchellh.lumix.lumixBellDidRing")
    static let lumixCommandPaletteDidToggle = Notification.Name("com.mitchellh.lumix.commandPaletteDidToggle")

    /// Toggle maximize of current window
    static let lumixMaximizeDidToggle = Notification.Name("com.mitchellh.lumix.maximizeDidToggle")
}

// NOTE: I am moving all of these to Notification.Name extensions over time. This
// namespace was the old namespace.
extension Lumix.Notification {
    /// Used to pass a configuration along when creating a new tab/window/split.
    static let NewSurfaceConfigKey = "com.mitchellh.lumix.newSurfaceConfig"

    /// Posted when a new split is requested. The sending object will be the surface that had focus. The
    /// userdata has one key "direction" with the direction to split to.
    static let lumixNewSplit = Notification.Name("com.mitchellh.lumix.newSplit")

    /// Close the calling surface.
    static let lumixCloseSurface = Notification.Name("com.mitchellh.lumix.closeSurface")

    /// Focus previous/next split. Has a SplitFocusDirection in the userinfo.
    static let lumixFocusSplit = Notification.Name("com.mitchellh.lumix.focusSplit")
    static let SplitDirectionKey = lumixFocusSplit.rawValue

    /// Goto tab. Has tab index in the userinfo.
    static let lumixGotoTab = Notification.Name("com.mitchellh.lumix.gotoTab")
    static let GotoTabKey = lumixGotoTab.rawValue

    /// New tab. Has base surface config requested in userinfo.
    static let lumixNewTab = Notification.Name("com.mitchellh.lumix.newTab")

    /// New window. Has base surface config requested in userinfo.
    static let lumixNewWindow = Notification.Name("com.mitchellh.lumix.newWindow")

    /// Toggle fullscreen of current window
    static let lumixToggleFullscreen = Notification.Name("com.mitchellh.lumix.toggleFullscreen")
    static let FullscreenModeKey = lumixToggleFullscreen.rawValue

    /// Notification sent to toggle split maximize/unmaximize.
    static let didToggleSplitZoom = Notification.Name("com.mitchellh.lumix.didToggleSplitZoom")

    /// Notification
    static let didReceiveInitialWindowFrame = Notification.Name("com.mitchellh.lumix.didReceiveInitialWindowFrame")
    static let FrameKey = "com.mitchellh.lumix.frame"

    /// Notification to render the inspector for a surface
    static let inspectorNeedsDisplay = Notification.Name("com.mitchellh.lumix.inspectorNeedsDisplay")

    /// Notification to show/hide the inspector
    static let didControlInspector = Notification.Name("com.mitchellh.lumix.didControlInspector")

    static let confirmClipboard = Notification.Name("com.mitchellh.lumix.confirmClipboard")
    static let ConfirmClipboardStrKey = confirmClipboard.rawValue + ".str"
    static let ConfirmClipboardStateKey = confirmClipboard.rawValue + ".state"
    static let ConfirmClipboardRequestKey = confirmClipboard.rawValue + ".request"

    /// Notification sent to the active split view to resize the split.
    static let didResizeSplit = Notification.Name("com.mitchellh.lumix.didResizeSplit")
    static let ResizeSplitDirectionKey = didResizeSplit.rawValue + ".direction"
    static let ResizeSplitAmountKey = didResizeSplit.rawValue + ".amount"

    /// Notification sent to the split root to equalize split sizes
    static let didEqualizeSplits = Notification.Name("com.mitchellh.lumix.didEqualizeSplits")

    /// Notification that renderer health changed
    static let didUpdateRendererHealth = Notification.Name("com.mitchellh.lumix.didUpdateRendererHealth")

    /// Notifications related to key sequences
    static let didContinueKeySequence = Notification.Name("com.mitchellh.lumix.didContinueKeySequence")
    static let didEndKeySequence = Notification.Name("com.mitchellh.lumix.didEndKeySequence")
    static let KeySequenceKey = didContinueKeySequence.rawValue + ".key"
}

// Make the input enum hashable.
extension lumix_input_key_e : @retroactive Hashable {}
