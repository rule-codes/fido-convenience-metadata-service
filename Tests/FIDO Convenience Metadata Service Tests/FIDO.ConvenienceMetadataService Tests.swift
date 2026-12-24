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
    func `3.1.3 a later serial is greater`() {
        let serial = FIDO.ConvenienceMetadataService.Serial(85)
        #expect(serial < serial.successor)
        #expect(!(serial.successor < serial))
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
}
