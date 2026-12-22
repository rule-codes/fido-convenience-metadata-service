public import FIDO

extension FIDO.ConvenienceMetadataService {
    // UNFROZEN: new parse failures add cases
    public enum Error: Swift::Error, Equatable {
        case invalidJSON(IETF.RFC.`8259`.Error)
        case notAnObject
        case missingMember(String)
        case invalidMember(String, reason: String)
    }
}

extension FIDO.ConvenienceMetadataService.Error: Swift.Hashable {}
