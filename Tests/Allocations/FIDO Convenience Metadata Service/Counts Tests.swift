#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import FIDO_Convenience_Metadata_Service
    import Testing

    extension Allocations {
        static let aaguid = IETF.RFC.`4122`.UUID(
            bytes: (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16)
        )

        static let english = try! IETF.RFC.`5646`.Tag("en-US")

        static let details = try! FIDO.Convenience.Metadata.Service.Details(
            names: [english: "Key"],
            icon: .init(light: try! IETF.RFC.`3986`.URI("data:image/png;base64,AA=="))
        )

        @Test
        func `Details.name reads the English name`() {
            Self.record("FIDO.Convenience.Metadata.Service.Details.name", expected: 0) {
                Benchmark.consume(Self.details.name)
            }
        }

        @Test
        func `Details.name(in:) reads a name`() {
            Self.record("FIDO.Convenience.Metadata.Service.Details.name(in:)", expected: 0) {
                Benchmark.consume(Self.details.name(in: Self.english))
            }
        }

        @Test
        func `Details.image(for:) reads an image`() {
            Self.record("FIDO.Convenience.Metadata.Service.Details.image(for:)", expected: 0) {
                Benchmark.consume(Self.details.image(for: .dark))
            }
        }

        @Test
        func `Payload.details(for:) reads an entry`() {
            let payload = FIDO.Convenience.Metadata.Service.Payload(
                serial: .init(1),
                entries: [Self.aaguid: Self.details]
            )
            Self.record("FIDO.Convenience.Metadata.Service.Payload.details(for:)", expected: 0) {
                Benchmark.consume(payload.details(for: Self.aaguid))
            }
        }

        @Test
        func `Details.init(names:icon:provider:) keeps its names`() throws {
            let names = [Self.english: "Key"]
            Self.record("FIDO.Convenience.Metadata.Service.Details.init(names:icon:provider:)", expected: 1) {
                Benchmark.consume(try? FIDO.Convenience.Metadata.Service.Details(names: names))
            }
        }

        @Test
        func `Payload.init(serial:entries:) keeps its entries`() {
            let entries = [Self.aaguid: Self.details]
            Self.record("FIDO.Convenience.Metadata.Service.Payload.init(serial:entries:)", expected: 1) {
                Benchmark.consume(FIDO.Convenience.Metadata.Service.Payload(serial: .init(1), entries: entries))
            }
        }
    }
#endif
