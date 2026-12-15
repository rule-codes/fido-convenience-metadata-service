public import FIDO

extension FIDO.ConvenienceMetadataService {
    public struct Details: Hashable, Sendable {
        public let names: [IETF.RFC.`5646`.Tag: String]
        public let icon: IETF.RFC.`3986`.URI?
        public let iconDark: IETF.RFC.`3986`.URI?
        public let providerLogoLight: IETF.RFC.`3986`.URI?
        public let providerLogoDark: IETF.RFC.`3986`.URI?

        public init(
            names: [IETF.RFC.`5646`.Tag: String],
            icon: IETF.RFC.`3986`.URI? = nil,
            iconDark: IETF.RFC.`3986`.URI? = nil,
            providerLogoLight: IETF.RFC.`3986`.URI? = nil,
            providerLogoDark: IETF.RFC.`3986`.URI? = nil
        ) throws(FIDO.ConvenienceMetadataService.Error) {
            guard names[Self.english] != nil else {
                throw .missingMember("friendlyNames.en-US")
            }
            self.names = names
            self.icon = icon
            self.iconDark = iconDark
            self.providerLogoLight = providerLogoLight
            self.providerLogoDark = providerLogoDark
        }
    }
}

extension FIDO.ConvenienceMetadataService.Details {
    static var english: IETF.RFC.`5646`.Tag {
        do throws(IETF.RFC.`5646`.Error) {
            return try IETF.RFC.`5646`.Tag("en-US")
        } catch {
            preconditionFailure("en-US is a language tag: \(error)")
        }
    }

    public var name: String {
        names[Self.english] ?? ""
    }

    public func name(in language: IETF.RFC.`5646`.Tag) -> String {
        names[language] ?? name
    }

    public func image(for appearance: FIDO.ConvenienceMetadataService.Appearance) -> IETF.RFC.`3986`.URI? {
        switch appearance {
        case .light: icon ?? providerLogoLight
        case .dark: iconDark ?? icon ?? providerLogoDark ?? providerLogoLight
        }
    }
}
