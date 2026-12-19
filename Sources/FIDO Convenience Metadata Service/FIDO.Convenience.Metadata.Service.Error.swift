public import FIDO

extension FIDO.Convenience.Metadata.Service {
    // UNFROZEN: new parse failures add cases
    public enum Error: Swift::Error, Sendable, Equatable {
        case invalidJSON(IETF.RFC.`8259`.Error)
        case notAnObject
        case missingMember(String)
        case invalidMember(String, reason: String)
    }
}
