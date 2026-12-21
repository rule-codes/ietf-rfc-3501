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
        let utf8 = text.utf8
        var index = utf8.startIndex

        func skipSpaces() {
            while index < utf8.endIndex, utf8[index] == 0x20 { index = utf8.index(after: index) }
        }

        func number(until stop: UInt8) -> Int? {
            var value = 0
            var count = 0
            while index < utf8.endIndex, utf8[index] != stop {
                let digit = Int(utf8[index]) - 0x30
                guard digit >= 0, digit <= 9, count < 18 else { return nil }
                value = value * 10 + digit
                count += 1
                index = utf8.index(after: index)
            }
            guard count > 0, index < utf8.endIndex else { return nil }
            index = utf8.index(after: index)
            return value
        }

        func lowercase(_ byte: UInt8) -> UInt8 { byte >= 0x41 && byte <= 0x5A ? byte + 0x20 : byte }

        skipSpaces()
        guard let day = number(until: 0x2D) else { return nil }
        var month: IETF.RFC.`3501`.Date.Month?
        for candidate in 1...12 {
            guard let value = IETF.RFC.`3501`.Date.Month(rawValue: candidate) else { continue }
            var cursor = index
            var matches = true
            for expected in value.abbreviation.utf8 {
                guard cursor < utf8.endIndex, lowercase(utf8[cursor]) == lowercase(expected) else {
                    matches = false
                    break
                }
                cursor = utf8.index(after: cursor)
            }
            if matches, cursor < utf8.endIndex, utf8[cursor] == 0x2D {
                month = value
                index = utf8.index(after: cursor)
                break
            }
        }
        guard let month, let year = number(until: 0x20) else { return nil }
        skipSpaces()
        guard let hour = number(until: 0x3A), let minute = number(until: 0x3A), let second = number(until: 0x20) else { return nil }
        skipSpaces()
        guard utf8.distance(from: index, to: utf8.endIndex) == 5, utf8[index] == 0x2B || utf8[index] == 0x2D else { return nil }
        let negative = utf8[index] == 0x2D
        index = utf8.index(after: index)
        var zoneDigits = 0
        while index < utf8.endIndex {
            let digit = Int(utf8[index]) - 0x30
            guard digit >= 0, digit <= 9 else { return nil }
            zoneDigits = zoneDigits * 10 + digit
            index = utf8.index(after: index)
        }
        self.init(
            date: .init(year: year, month: month, day: day),
            hour: hour,
            minute: minute,
            second: second,
            zone: (negative ? -1 : 1) * (zoneDigits / 100 * 60 + zoneDigits % 100)
        )
    }
}

extension IETF.RFC.`3501`.Date.Time: CustomStringConvertible {

    public var description: String {
        func pad(_ value: Int, _ width: Int, _ fill: Character, into result: inout String) {
            let digits = String(value)
            for _ in digits.utf8.count..<max(digits.utf8.count, width) { result.append(fill) }
            result.append(digits)
        }
        var result = ""
        result.reserveCapacity(26)
        pad(date.day, 2, " ", into: &result)
        result.append("-")
        result.append(date.month.abbreviation)
        result.append("-")
        pad(date.year, 4, "0", into: &result)
        result.append(" ")
        pad(hour, 2, "0", into: &result)
        result.append(":")
        pad(minute, 2, "0", into: &result)
        result.append(":")
        pad(second, 2, "0", into: &result)
        result.append(zone < 0 ? " -" : " +")
        let magnitude = abs(zone)
        pad(magnitude / 60, 2, "0", into: &result)
        pad(magnitude % 60, 2, "0", into: &result)
        return result
    }
}
