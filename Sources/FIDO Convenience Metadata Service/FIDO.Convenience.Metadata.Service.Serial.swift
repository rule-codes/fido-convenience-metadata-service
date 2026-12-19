public import FIDO

extension FIDO.Convenience.Metadata.Service {
    public struct Serial: Hashable, Sendable {
        public let number: UInt64

        public init(_ number: UInt64) {
            self.number = number
        }
    }
}

extension FIDO.Convenience.Metadata.Service.Serial: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.number < rhs.number
    }
}

extension FIDO.Convenience.Metadata.Service.Serial {
    public var successor: Self { Self(number + 1) }
}
