public import FIDO

extension FIDO.ConvenienceMetadataService {
    @frozen public enum Appearance: Hashable, Sendable, CaseIterable {
        case light
        case dark
    }
}
