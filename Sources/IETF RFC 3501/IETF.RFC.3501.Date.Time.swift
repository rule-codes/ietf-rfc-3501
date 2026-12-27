extension IETF.RFC.`3501`.Date {

    public struct Time: Sendable, Hashable {

        public let date: IETF.RFC.`3501`.Date

        public let hour: Int

        public let minute: Int

        public let second: Int

        public let zone: Int

        public init(
            date: IETF.RFC.`3501`.Date,
            hour: some BinaryInteger,
            minute: some BinaryInteger,
            second: some BinaryInteger,
            zone: some BinaryInteger
        ) {
            self.date = date
            self.hour = Int(clamping: hour)
            self.minute = Int(clamping: minute)
            self.second = Int(clamping: second)
            self.zone = Int(clamping: zone)
        }
    }
}

extension IETF.RFC.`3501`.Date.Time {

    public init?(parsing text: some StringProtocol) {
        var fields = Fields(text)
        fields.spaces()
        guard let day = fields.number(until: 0x2D), let month = fields.month(), let year = fields.number(until: 0x20) else { return nil }
        fields.spaces()
        guard let hour = fields.number(until: 0x3A), let minute = fields.number(until: 0x3A), let second = fields.number(until: 0x20) else { return nil }
        fields.spaces()
        guard let zone = fields.zone(), fields.current == nil else { return nil }
        self.init(
            date: .init(year: year, month: month, day: day),
            hour: hour,
            minute: minute,
            second: second,
            zone: zone
        )
    }
}

extension IETF.RFC.`3501`.Date.Time: CustomStringConvertible {

    public var description: String {
        func pad(_ digits: String, _ width: Int, _ fill: Character, into result: inout String) {
            var length = digits.utf8.count
            while length < width {
                result.append(fill)
                length += 1
            }
            result.append(digits)
        }
        var result = ""
        result.reserveCapacity(26)
        pad(String(date.day), 2, " ", into: &result)
        result.append("-")
        result.append(date.month.abbreviation)
        result.append("-")
        pad(String(date.year), 4, "0", into: &result)
        result.append(" ")
        pad(String(hour), 2, "0", into: &result)
        result.append(":")
        pad(String(minute), 2, "0", into: &result)
        result.append(":")
        pad(String(second), 2, "0", into: &result)
        result.append(zone < 0 ? " -" : " +")
        let magnitude = zone.magnitude
        pad(String(magnitude / 60), 2, "0", into: &result)
        pad(String(magnitude % 60), 2, "0", into: &result)
        return result
    }
}
