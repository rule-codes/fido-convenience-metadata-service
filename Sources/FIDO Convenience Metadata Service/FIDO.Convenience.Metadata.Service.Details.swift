public import FIDO

extension FIDO.Convenience.Metadata.Service {
    public struct Details: Hashable, Sendable {
        public let names: [IETF.RFC.`5646`.Tag: String]
        public let icon: Image
        public let provider: Image

        public init(
            names: [IETF.RFC.`5646`.Tag: String],
            icon: Image = Image(),
            provider: Image = Image()
        ) throws(FIDO.Convenience.Metadata.Service.Error) {
            guard names[Self.english] != nil else {
                throw .missingMember("friendlyNames.en-US")
            }
            self.names = names
            self.icon = icon
            self.provider = provider
        }
    }
}

extension FIDO.Convenience.Metadata.Service.Details {
    static let english: IETF.RFC.`5646`.Tag = {
        do throws(IETF.RFC.`5646`.Error) {
            return try IETF.RFC.`5646`.Tag("en-US")
        } catch {
            preconditionFailure("en-US is a language tag: \(error)")
        }
    }()

    public var name: String {
        names[Self.english] ?? ""
    }

    public func name(in language: IETF.RFC.`5646`.Tag) -> String {
        names[language] ?? name
    }

    public func image(for appearance: FIDO.Convenience.Metadata.Service.Appearance) -> IETF.RFC.`3986`.URI? {
        switch appearance {
        case .light: icon.light ?? provider.light
        case .dark: icon.dark ?? icon.light ?? provider.dark ?? provider.light
        }
    }
}
