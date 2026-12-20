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
        let fields = text.split(separator: " ", omittingEmptySubsequences: true)
        guard fields.count == 3 else { return nil }
        let parts = fields[0].split(separator: "-", omittingEmptySubsequences: false)
        let clock = fields[1].split(separator: ":", omittingEmptySubsequences: false)
        let offset = fields[2]
        guard parts.count == 3, clock.count == 3, offset.count == 5,
            let day = Int(parts[0]), let year = Int(parts[2]),
            let month = IETF.RFC.`3501`.Date.Month.allCases.first(where: {
                $0.abbreviation.lowercased() == parts[1].lowercased()
            }),
            let hour = Int(clock[0]), let minute = Int(clock[1]), let second = Int(clock[2]),
            let sign = offset.first, sign == "+" || sign == "-",
            let hours = Int(offset.dropFirst().prefix(2)), let minutes = Int(offset.suffix(2))
        else { return nil }
        self.init(
            date: .init(year: year, month: month, day: day),
            hour: hour,
            minute: minute,
            second: second,
            zone: (sign == "-" ? -1 : 1) * (hours * 60 + minutes)
        )
    }
}

extension IETF.RFC.`3501`.Date.Time: CustomStringConvertible {

    public var description: String {
        func pad(_ value: Int, _ width: Int, _ fill: Character = "0") -> String {
            let digits = String(value)
            return String(repeating: fill, count: max(0, width - digits.count)) + digits
        }
        let magnitude = abs(zone)
        return "\(pad(date.day, 2, " "))-\(date.month.abbreviation)-\(pad(date.year, 4)) "
            + "\(pad(hour, 2)):\(pad(minute, 2)):\(pad(second, 2)) "
            + "\(zone < 0 ? "-" : "+")\(pad(magnitude / 60, 2))\(pad(magnitude % 60, 2))"
    }
}
