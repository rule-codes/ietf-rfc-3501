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

extension IETF.RFC.`3501`.Date {
    @available(
        *,
        deprecated,
        message: "rewrite: IETF.RFC.`3501`.Date(year: $0, month: .init(clamping: $1), day: $2)"
    )
    public init(year: Int, month: Int, day: Int) {
        self.init(year: year, month: Month(clamping: month), day: day)
    }
}
