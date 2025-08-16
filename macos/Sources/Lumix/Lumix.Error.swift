extension Lumix {
    /// Possible errors from internal Lumix calls.
    enum Error: Swift.Error, CustomLocalizedStringResourceConvertible {
        case apiFailed

        var localizedStringResource: LocalizedStringResource {
            switch self {
            case .apiFailed: return "liblumix API call failed"
            }
        }
    }
}
