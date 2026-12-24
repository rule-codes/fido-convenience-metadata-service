#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import FIDO_Convenience_Metadata_Service
    import Testing

    extension Allocations {
        static let aaguid = IETF.RFC.`9562`.UUID(
            bytes: (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16)
        )

        static let english: IETF.RFC.`5646`.Tag = {
            do throws(IETF.RFC.`5646`.Error) {
                return try IETF.RFC.`5646`.Tag("en-US")
            } catch {
                preconditionFailure("en-US is a language tag: \(error)")
            }
        }()

        static let icon: IETF.RFC.`3986`.URI = {
            do throws(IETF.RFC.`3986`.Error) {
                return try IETF.RFC.`3986`.URI("data:image/png;base64,AA==")
            } catch {
                preconditionFailure("the counted icon is a URI: \(error)")
            }
        }()

        static let details: FIDO.ConvenienceMetadataService.Details = {
            do throws(FIDO.ConvenienceMetadataService.Error) {
                return try FIDO.ConvenienceMetadataService.Details(names: [english: "Key"], icon: .init(light: icon))
            } catch {
                preconditionFailure("the counted details have an English name: \(error)")
            }
        }()

        static let text: [UInt8] = Array(
            #"{"no":1,"01020304-0506-0708-090a-0b0c0d0e0f10":{"friendlyNames":{"en-US":"Key"}}}"#.utf8
        )

        @Test
        func `Details.name reads the English name`() {
            Self.record("FIDO.ConvenienceMetadataService.Details.name", expected: 0) {
                Benchmark.consume(Self.details.name)
            }
        }

        @Test
        func `Details.name(in:) reads a name`() {
            Self.record("FIDO.ConvenienceMetadataService.Details.name(in:)", expected: 0) {
                Benchmark.consume(Self.details.name(in: Self.english))
            }
        }

        @Test
        func `Details.image(for:) reads an image`() {
            Self.record("FIDO.ConvenienceMetadataService.Details.image(for:)", expected: 0) {
                Benchmark.consume(Self.details.image(for: .dark))
            }
        }

        @Test
        func `Payload.details(for:) reads an entry`() {
            let payload = FIDO.ConvenienceMetadataService.Payload(
                serial: .init(1),
                entries: [Self.aaguid: Self.details]
            )
            Self.record("FIDO.ConvenienceMetadataService.Payload.details(for:)", expected: 0) {
                Benchmark.consume(payload.details(for: Self.aaguid))
            }
        }

        @Test
        func `Details.init(names:icon:provider:) keeps its names`() {
            let names = [Self.english: "Key"]
            Self.record("FIDO.ConvenienceMetadataService.Details.init(names:icon:provider:)", expected: 1) {
                do throws(FIDO.ConvenienceMetadataService.Error) {
                    Benchmark.consume(try FIDO.ConvenienceMetadataService.Details(names: names))
                } catch {}
            }
        }

        @Test
        func `Payload.init(serial:entries:) keeps its entries`() {
            let entries = [Self.aaguid: Self.details]
            Self.record("FIDO.ConvenienceMetadataService.Payload.init(serial:entries:)", expected: 1) {
                Benchmark.consume(FIDO.ConvenienceMetadataService.Payload(serial: .init(1), entries: entries))
            }
        }

        @Test
        func `Payload.init(decoding:) reads one entry`() {
            Self.record("FIDO.ConvenienceMetadataService.Payload.init(decoding:)", expected: 93) {
                // CEILING: the bytes are parsed into a JSON object tree, then into the entries and names dictionaries
                do throws(FIDO.ConvenienceMetadataService.Error) {
                    Benchmark.consume(try FIDO.ConvenienceMetadataService.Payload(decoding: Self.text))
                } catch {}
            }
        }
    }
#endif
