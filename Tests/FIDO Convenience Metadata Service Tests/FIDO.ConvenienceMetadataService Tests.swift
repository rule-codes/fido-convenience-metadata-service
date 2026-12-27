import FIDO_Convenience_Metadata_Service
import Testing

@Suite
struct `FIDO.ConvenienceMetadataService Tests` {
    static let payload = #"""
        {"no":85,"ea9b8d66-4d01-1d21-3ce4-b6b48cb575d4":{"friendlyNames":{"en-US":"Google Password Manager"},"providerLogoLight":"data:image/svg+xml;base64,PHN2Zy8+"},"cb69481e-8ff7-4039-93ec-0a2729a154a8":{"friendlyNames":{"en-US":"YubiKey 5 Series with NFC","ja-Hani-JP":"YubiKey 5 シリーズ (NFC 搭載)"},"icon":"data:image/png;base64,iVBORw0K"}}
        """#

    static func uuid(_ text: String) throws(IETF.RFC.`9562`.UUID.Error) -> IETF.RFC.`9562`.UUID {
        try IETF.RFC.`9562`.UUID(text)
    }
}

extension `FIDO.ConvenienceMetadataService Tests` {
    @Test
    func `3.1.3 the payload reads its serial and entries`() throws {
        let payload = try FIDO.ConvenienceMetadataService.Payload(decoding: Array(Self.payload.utf8))
        #expect(payload.serial == .init(85))
        #expect(payload.serial.successor == .init(86))
        #expect(payload.entries.count == 2)
        #expect(payload.details(for: try Self.uuid("ea9b8d66-4d01-1d21-3ce4-b6b48cb575d4"))?.name == "Google Password Manager")
    }

    @Test
    func `3.1.1 a name falls back to en-US`() throws {
        let payload = try FIDO.ConvenienceMetadataService.Payload(decoding: Array(Self.payload.utf8))
        let details = try #require(payload.details(for: try Self.uuid("cb69481e-8ff7-4039-93ec-0a2729a154a8")))
        #expect(details.name(in: try IETF.RFC.`5646`.Tag("ja-Hani-JP")) == "YubiKey 5 シリーズ (NFC 搭載)")
        #expect(details.name(in: try IETF.RFC.`5646`.Tag("nl-NL")) == "YubiKey 5 Series with NFC")
    }

    @Test
    func `3.1.2 the icon is shown before the provider logo`() throws {
        let payload = try FIDO.ConvenienceMetadataService.Payload(decoding: Array(Self.payload.utf8))
        let key = try #require(payload.details(for: try Self.uuid("cb69481e-8ff7-4039-93ec-0a2729a154a8")))
        #expect(key.image(for: .light)?.value == "data:image/png;base64,iVBORw0K")
        #expect(key.image(for: .dark)?.value == "data:image/png;base64,iVBORw0K")
        let manager = try #require(payload.details(for: try Self.uuid("ea9b8d66-4d01-1d21-3ce4-b6b48cb575d4")))
        #expect(manager.image(for: .light)?.value == "data:image/svg+xml;base64,PHN2Zy8+")
        #expect(manager.image(for: .dark)?.value == "data:image/svg+xml;base64,PHN2Zy8+")
    }

    @Test
    func `3.1.2 an English name is required`() {
        #expect(throws: FIDO.ConvenienceMetadataService.Error.missingMember("friendlyNames.en-US")) {
            try FIDO.ConvenienceMetadataService.Payload(
                decoding: Array(#"{"no":1,"ea9b8d66-4d01-1d21-3ce4-b6b48cb575d4":{"friendlyNames":{"de-AT":"Schlüssel"}}}"#.utf8)
            )
        }
    }

    @Test
    func `3.1.3 a later serial is greater`() throws {
        let serial = FIDO.ConvenienceMetadataService.Serial(85)
        let later = try #require(serial.successor)
        #expect(serial < later)
        #expect(!(later < serial))
        #expect(!(serial < serial))
    }

    @Test
    func `the greatest serial has no successor`() {
        #expect(FIDO.ConvenienceMetadataService.Serial(.max - 1).successor == .init(.max))
        #expect(FIDO.ConvenienceMetadataService.Serial(.max).successor == nil)
    }

    @Test
    func `3.1.3 the serial number is required`() {
        #expect(throws: FIDO.ConvenienceMetadataService.Error.missingMember("no")) {
            try FIDO.ConvenienceMetadataService.Payload(decoding: Array("{}".utf8))
        }
    }

    @Test
    func `the all-zero AAGUID names no provider`() throws {
        let zero = try Self.uuid("00000000-0000-0000-0000-000000000000")
        let payload = FIDO.ConvenienceMetadataService.Payload(
            serial: .init(1),
            entries: [zero: try .init(names: [try IETF.RFC.`5646`.Tag("en-US"): "Nobody"])]
        )
        #expect(payload.details(for: zero) == nil)
    }

    @Test
    func `3.1.2 the dark icon is shown on a dark background`() throws {
        let light = try IETF.RFC.`3986`.URI("data:image/png;base64,AA==")
        let dark = try IETF.RFC.`3986`.URI("data:image/png;base64,AQ==")
        let english = try IETF.RFC.`5646`.Tag("en-US")
        let icons = try FIDO.ConvenienceMetadataService.Details(names: [english: "Key"], icon: .init(light: light, dark: dark))
        #expect(icons.image(for: .light) == light)
        #expect(icons.image(for: .dark) == dark)
        let logos = try FIDO.ConvenienceMetadataService.Details(names: [english: "Key"], provider: .init(light: light, dark: dark))
        #expect(logos.image(for: .light) == light)
        #expect(logos.image(for: .dark) == dark)
        let bare = try FIDO.ConvenienceMetadataService.Details(names: [english: "Key"])
        #expect(bare.image(for: .light) == nil)
        #expect(bare.image(for: .dark) == nil)
    }

    @Test
    func `3.1.2 an entry reads its four images`() throws {
        let payload = try FIDO.ConvenienceMetadataService.Payload(
            decoding: Array(
                Self.entry(
                    #"{"friendlyNames":{"en-US":"Key"},"icon":"data:,a","iconDark":"data:,b","providerLogoLight":"data:,c","providerLogoDark":"data:,d"}"#
                ).utf8
            )
        )
        let details = try #require(payload.details(for: try Self.uuid(Self.key)))
        #expect(details.icon.light?.value == "data:,a")
        #expect(details.icon.dark?.value == "data:,b")
        #expect(details.provider.light?.value == "data:,c")
        #expect(details.provider.dark?.value == "data:,d")
    }

    @Test
    func `3.1.2 a null image is no image`() throws {
        let payload = try FIDO.ConvenienceMetadataService.Payload(
            decoding: Array(Self.entry(#"{"friendlyNames":{"en-US":"Key"},"icon":null}"#).utf8)
        )
        let details = try #require(payload.details(for: try Self.uuid(Self.key)))
        #expect(details.icon.light == nil)
    }

    static let key = "ea9b8d66-4d01-1d21-3ce4-b6b48cb575d4"

    static func entry(_ details: String) -> String {
        #"{"no":1,""# + key + #"":"# + details + "}"
    }

    @Test(arguments: [
        ("[]", FIDO.ConvenienceMetadataService.Error.notAnObject),
        (#"{"no":"1"}"#, .invalidMember("no", reason: "must be a whole number")),
        (#"{"no":-1}"#, .invalidMember("no", reason: "must be a whole number")),
        (#"{"no":1.5}"#, .invalidMember("no", reason: "must be a whole number")),
        (#"{"no":1,"key":{}}"#, .invalidMember("key", reason: "must be an AAGUID")),
        (entry("[]"), .invalidMember(key, reason: "must be an object")),
        (entry("{}"), .missingMember("\(key).friendlyNames")),
        (entry(#"{"friendlyNames":{"en-US":1}}"#), .invalidMember("\(key).friendlyNames", reason: "must hold strings")),
        (entry(#"{"friendlyNames":{"e n":"Key"}}"#), .invalidMember("\(key).friendlyNames", reason: "e n is not a language tag")),
        (entry(#"{"friendlyNames":{"en-US":"Key"},"icon":1}"#), .invalidMember("\(key).icon", reason: "must be a data: URL")),
        (entry(#"{"friendlyNames":{"en-US":"Key"},"iconDark":"a b"}"#), .invalidMember("\(key).iconDark", reason: "must be a data: URL")),
    ])
    func `3.1 a payload of another shape is refused`(text: String, error: FIDO.ConvenienceMetadataService.Error) {
        #expect(throws: error) { try FIDO.ConvenienceMetadataService.Payload(decoding: Array(text.utf8)) }
    }

    @Test
    func `3.1 text that is no JSON is refused with the error of the parser`() {
        let error = #expect(throws: FIDO.ConvenienceMetadataService.Error.self) {
            try FIDO.ConvenienceMetadataService.Payload(decoding: Array("{".utf8))
        }
        guard case .invalidJSON = error else {
            Issue.record("expected the error of the parser, got \(String(describing: error))")
            return
        }
    }
}
