public import FIDO

extension FIDO.ConvenienceMetadataService {
    public struct Serial: Hashable, Sendable, Comparable {
        public let number: UInt64

        public init(_ number: UInt64) {
            self.number = number
        }

        public static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.number < rhs.number
        }
    }
}

extension FIDO.ConvenienceMetadataService.Serial {
    public var successor: Self { Self(number + 1) }
}
