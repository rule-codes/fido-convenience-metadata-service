public import FIDO

extension FIDO.ConvenienceMetadataService {
    public struct Serial: Hashable, Sendable {
        public let number: UInt64

        public init(_ number: UInt64) {
            self.number = number
        }
    }
}

extension FIDO.ConvenienceMetadataService.Serial: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.number < rhs.number
    }
}

extension FIDO.ConvenienceMetadataService.Serial {
    public var successor: Self? {
        let (next, overflow) = number.addingReportingOverflow(1)
        return overflow ? nil : Self(next)
    }
}
