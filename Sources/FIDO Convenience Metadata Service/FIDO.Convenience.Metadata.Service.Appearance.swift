public import FIDO

extension FIDO.Convenience.Metadata.Service {
    @frozen public enum Appearance: Hashable, Sendable, CaseIterable {
        case light
        case dark
    }
}
