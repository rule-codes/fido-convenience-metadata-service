public import FIDO

extension FIDO.Convenience.Metadata.Service.Details {
    public struct Image: Hashable, Sendable {
        public let light: IETF.RFC.`3986`.URI?
        public let dark: IETF.RFC.`3986`.URI?

        public init(
            light: IETF.RFC.`3986`.URI? = nil,
            dark: IETF.RFC.`3986`.URI? = nil
        ) {
            self.light = light
            self.dark = dark
        }
    }
}
