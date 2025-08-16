import LumixKit

extension FullscreenMode {
    /// Initialize from a Lumix fullscreen action.
    static func from(lumix: lumix_action_fullscreen_e) -> Self? {
        return switch lumix {
        case LUMIX_FULLSCREEN_NATIVE:
                .native

        case LUMIX_FULLSCREEN_NON_NATIVE:
                .nonNative

        case LUMIX_FULLSCREEN_NON_NATIVE_VISIBLE_MENU:
                .nonNativeVisibleMenu

        case LUMIX_FULLSCREEN_NON_NATIVE_PADDED_NOTCH:
                .nonNativePaddedNotch

        default:
            nil
        }
    }
}
