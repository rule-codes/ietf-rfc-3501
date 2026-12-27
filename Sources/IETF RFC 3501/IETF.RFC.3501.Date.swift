extension IETF.RFC.`3501` {

    public struct Date: Sendable, Hashable {

        public let year: Int

        public let month: Month

        public let day: Int

        public init(year: some BinaryInteger, month: Month, day: some BinaryInteger) {
            self.year = Int(clamping: year)
            self.month = month
            self.day = Int(clamping: day)
        }
    }
}

extension IETF.RFC.`3501`.Date: Swift.Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.year, lhs.month.rawValue, lhs.day) < (rhs.year, rhs.month.rawValue, rhs.day)
    }
}
