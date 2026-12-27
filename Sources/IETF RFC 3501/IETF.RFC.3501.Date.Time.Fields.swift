extension IETF.RFC.`3501`.Date.Time {

    struct Fields {

        var following: Substring.UTF8View.Iterator

        var current: UInt8?
    }
}

extension IETF.RFC.`3501`.Date.Time.Fields {

    init(_ text: some StringProtocol) {
        var bytes = Substring(text).utf8.makeIterator()
        let first = bytes.next()
        self.init(following: bytes, current: first)
    }

    mutating func skip(_ byte: UInt8) -> Bool {
        guard current == byte else { return false }
        current = following.next()
        return true
    }

    mutating func spaces() {
        while skip(0x20) {}
    }

    mutating func digit() -> UInt8? {
        guard let byte = current, byte >= 0x30, byte <= 0x39 else { return nil }
        current = following.next()
        return byte - 0x30
    }

    mutating func number(until stop: UInt8) -> Int? {
        guard let first = digit() else { return nil }
        var value = Int64(first)
        var count = 1
        while let next = digit() {
            guard count < 18 else { return nil }
            value = value &* 10 &+ Int64(next)
            count += 1
        }
        return skip(stop) ? Int(exactly: value) : nil
    }

    static func lowercase(_ letter: UInt8?) -> UInt8? { letter.map { $0 | 0x20 } }

    mutating func letter() -> UInt8? {
        let letter = Self.lowercase(current)
        current = following.next()
        return letter
    }

    mutating func month() -> IETF.RFC.`3501`.Date.Month? {
        let (first, second, third) = (letter(), letter(), letter())
        guard skip(0x2D) else { return nil }
        for month in (1...12).lazy.compactMap(IETF.RFC.`3501`.Date.Month.init(rawValue:)) {
            var name = month.abbreviation.utf8.makeIterator()
            if Self.lowercase(name.next()) == first, Self.lowercase(name.next()) == second, Self.lowercase(name.next()) == third {
                return month
            }
        }
        return nil
    }

    mutating func zone() -> Int? {
        let negative = skip(0x2D)
        guard negative || skip(0x2B),
            let hourTens = digit(), let hourUnits = digit(), let minuteTens = digit(), let minuteUnits = digit()
        else { return nil }
        let offset = (Int(hourTens) * 10 + Int(hourUnits)) * 60 + Int(minuteTens) * 10 + Int(minuteUnits)
        return negative ? -offset : offset
    }
}
