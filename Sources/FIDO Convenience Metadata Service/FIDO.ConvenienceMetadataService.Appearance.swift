public import FIDO

extension FIDO.ConvenienceMetadataService {
    @frozen public enum Appearance: Hashable, CaseIterable {
        case light
        case dark
    }
}
