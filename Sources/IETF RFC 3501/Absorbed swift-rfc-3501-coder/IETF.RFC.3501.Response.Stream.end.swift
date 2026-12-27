#if Coder
    public import Byte

    extension IETF.RFC.`3501`.Response.Stream {

        public mutating func append(_ bytes: some Swift::Collection<Byte>) {
            if let array = bytes as? [Byte] {
                append(array)
            } else {
                append(Array(bytes))
            }
        }

        mutating func append(_ bytes: [Byte]) {
            discard()
            buffer.append(contentsOf: bytes)
        }

        public mutating func next() -> [Byte]? {
            while true {
                let tail = unread(from: searched)
                guard let lineFeed = tail.firstIndex(where: { $0.bitPattern == 0x0A }) else {
                    searched = max(searched, UInt(unread.count))
                    return nil
                }
                let ending = tail[lineFeed...]
                let following = ending.dropFirst()
                let ended = unread.dropLast(following.count)
                guard let count = Self.literal(unread(from: line).dropLast(ending.count)) else {
                    start = following.startIndex
                    line = 0
                    searched = 0
                    return Array(ended)
                }
                let (literalEnd, overflow) = UInt(ended.count).addingReportingOverflow(count)
                line = overflow ? .max : literalEnd
                searched = line
            }
        }

        mutating func discard() {
            let unread = self.unread.count
            let read = buffer.count - unread
            guard read >= unread else { return }
            buffer.removeFirst(read)
            start = 0
        }

        static func literal(_ line: ArraySlice<Byte>) -> UInt? {
            var digits = line
            if digits.last?.bitPattern == 0x0D { digits = digits.dropLast() }
            guard digits.last?.bitPattern == 0x7D else { return nil }
            digits = digits.dropLast()
            if digits.last?.bitPattern == 0x2B { digits = digits.dropLast() }
            let number = digits.suffix(digits.reversed().prefix { $0.bitPattern >= 0x30 && $0.bitPattern <= 0x39 }.count)
            guard digits.dropLast(number.count).last?.bitPattern == 0x7B else { return nil }
            return UInt(String(decoding: number, as: UTF8.self))
        }
    }
#endif
