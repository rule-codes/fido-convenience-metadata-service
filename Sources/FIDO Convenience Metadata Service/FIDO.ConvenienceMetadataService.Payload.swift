internal import Byte
public import FIDO

extension FIDO.ConvenienceMetadataService {
    public struct Payload: Hashable, Sendable {
        public let serial: Serial
        public let entries: [IETF.RFC.`9562`.UUID: Details]

        public init(serial: Serial, entries: [IETF.RFC.`9562`.UUID: Details]) {
            self.serial = serial
            self.entries = entries
        }
    }
}

extension FIDO.ConvenienceMetadataService.Payload {
    public func details(for aaguid: IETF.RFC.`9562`.UUID) -> FIDO.ConvenienceMetadataService.Details? {
        aaguid.isNil ? nil : entries[aaguid]
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(FIDO.ConvenienceMetadataService.Error) {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(bytes.map { Byte(bitPattern: $0) })
        } catch {
            throw .invalidJSON(error)
        }
        guard let object = value.object else { throw .notAnObject }
        guard let no = object["no"] else { throw .missingMember("no") }
        guard let signed = no.number?.int64, let number = UInt64(exactly: signed) else { throw .invalidMember("no", reason: "must be a whole number") }
        var entries: [IETF.RFC.`9562`.UUID: FIDO.ConvenienceMetadataService.Details] = [:]
        for (key, member) in object where key != "no" {
            let aaguid: IETF.RFC.`9562`.UUID
            do throws(IETF.RFC.`9562`.UUID.Error) {
                aaguid = try IETF.RFC.`9562`.UUID(key)
            } catch {
                throw .invalidMember(key, reason: "must be an AAGUID")
            }
            guard let details = member.object else { throw .invalidMember(key, reason: "must be an object") }
            entries[aaguid] = try Self.details(details, key)
        }
        self.init(serial: .init(number), entries: entries)
    }

    static func details(
        _ object: IETF.RFC.`8259`.Object,
        _ key: String
    ) throws(FIDO.ConvenienceMetadataService.Error) -> FIDO.ConvenienceMetadataService.Details {
        guard let friendly = object["friendlyNames"]?.object else { throw .missingMember("\(key).friendlyNames") }
        var names: [IETF.RFC.`5646`.Tag: String] = [:]
        for (language, value) in friendly {
            guard let name = value.string else { throw .invalidMember("\(key).friendlyNames", reason: "must hold strings") }
            do throws(IETF.RFC.`5646`.Error) {
                names[try IETF.RFC.`5646`.Tag(language)] = name
            } catch {
                throw .invalidMember("\(key).friendlyNames", reason: "\(language) is not a language tag")
            }
        }
        return try FIDO.ConvenienceMetadataService.Details(
            names: names,
            icon: FIDO.ConvenienceMetadataService.Details.Image(
                light: uri(object, "icon", key),
                dark: uri(object, "iconDark", key)
            ),
            provider: FIDO.ConvenienceMetadataService.Details.Image(
                light: uri(object, "providerLogoLight", key),
                dark: uri(object, "providerLogoDark", key)
            )
        )
    }

    static func uri(
        _ object: IETF.RFC.`8259`.Object,
        _ name: String,
        _ key: String
    ) throws(FIDO.ConvenienceMetadataService.Error) -> IETF.RFC.`3986`.URI? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let text = value.string else { throw .invalidMember("\(key).\(name)", reason: "must be a data: URL") }
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .invalidMember("\(key).\(name)", reason: "must be a data: URL")
        }
    }
}
