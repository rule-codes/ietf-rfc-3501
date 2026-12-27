#if Coder
    import Byte

    extension IETF.RFC.`3501`.Response.Scanner {

        static let atomStops: Set<UInt8> = [0x20, 0x28, 0x29, 0x5B, 0x5D, 0x7B, 0x22, 0x0D, 0x0A]
        static let astringStops: Set<UInt8> = [0x20, 0x28, 0x29, 0x7B, 0x22, 0x0D, 0x0A]
        static let wordStops: Set<UInt8> = [0x20, 0x29, 0x0D, 0x0A]

        init<Input: Swift::Collection<Byte>>(_ input: Input) {
            let bytes = (input as? [Byte]) ?? Array(input)
            self.init(remaining: bytes[...])
        }

        var position: Int { remaining.startIndex }

        var isAtEnd: Bool {
            current == nil || current == 0x0D || current == 0x0A
        }

        var current: UInt8? { remaining.first?.bitPattern }

        mutating func skip(_ byte: UInt8) -> Bool {
            guard current == byte else { return false }
            remaining = remaining.dropFirst()
            return true
        }

        mutating func expect(_ byte: UInt8) throws(IETF.RFC.`3501`.Response.Error) {
            guard skip(byte) else {
                throw .expected(byte, at: position)
            }
        }

        mutating func spaces() {
            remaining = remaining.drop { $0.bitPattern == 0x20 }
        }

        mutating func run(while matches: (UInt8) -> Bool) -> ArraySlice<Byte> {
            let run = remaining.prefix { matches($0.bitPattern) }
            remaining = remaining.dropFirst(run.count)
            return run
        }

        mutating func atom(stoppingAt stops: Set<UInt8> = Self.atomStops) -> String {
            String(decoding: run { !stops.contains($0) }, as: UTF8.self)
        }

        mutating func number() throws(IETF.RFC.`3501`.Response.Error) -> UInt32 {
            let start = position
            guard let value = UInt32(String(decoding: run { $0 >= 0x30 && $0 <= 0x39 }, as: UTF8.self)) else {
                throw .expectedNumber(at: start)
            }
            return value
        }

        mutating func rest() -> String {
            String(decoding: run { $0 != 0x0D && $0 != 0x0A }, as: UTF8.self)
        }

        mutating func quoted() throws(IETF.RFC.`3501`.Response.Error) -> [Byte] {
            try expect(0x22)
            var value: [Byte] = []
            while let byte = remaining.first, byte.bitPattern != 0x22 {
                remaining = remaining.dropFirst()
                switch byte.bitPattern {
                case 0x5C:
                    guard let escaped = remaining.first else { throw .malformed("unterminated quoted string") }
                    value.append(escaped)
                    remaining = remaining.dropFirst()

                default:
                    value.append(byte)
                }
            }
            try expect(0x22)
            return value
        }

        mutating func literal() throws(IETF.RFC.`3501`.Response.Error) -> [Byte] {
            try expect(0x7B)
            let count = try number()
            _ = skip(0x2B)
            try expect(0x7D)
            _ = skip(0x0D)
            try expect(0x0A)
            guard let length = Int(exactly: count), length <= remaining.count else {
                throw .malformed("literal runs past the response")
            }
            defer { remaining = remaining.dropFirst(length) }
            return Array(remaining.prefix(length))
        }

        mutating func nstring() throws(IETF.RFC.`3501`.Response.Error) -> [Byte]? {
            switch current {
            case 0x22: return try quoted()
            case 0x7B: return try literal()

            default:
                let word = atom()
                guard word.uppercased() == "NIL" else { throw .expectedString(at: position) }
                return nil
            }
        }

        mutating func astring() throws(IETF.RFC.`3501`.Response.Error) -> [Byte] {
            switch current {
            case 0x22: return try quoted()
            case 0x7B: return try literal()
            default: return Array(run { !Self.astringStops.contains($0) })
            }
        }

        mutating func words() throws(IETF.RFC.`3501`.Response.Error) -> [String] {
            try expect(0x28)
            var words: [String] = []
            spaces()
            while current != 0x29 {
                guard !isAtEnd else { throw .malformed("unterminated list") }
                words.append(atom(stoppingAt: Self.wordStops))
                spaces()
            }
            try expect(0x29)
            return words
        }

        mutating func value(depth: Int = 0) throws(IETF.RFC.`3501`.Response.Error) -> [Byte] {
            guard depth < 128 else { throw .malformed("value nesting limit") }
            let start = remaining
            switch current {
            case nil:
                throw .malformed("missing value")

            case 0x28:
                try expect(0x28)
                spaces()
                while !skip(0x29) { _ = try value(depth: depth + 1) }

            case 0x22:
                _ = try quoted()

            case 0x7B:
                _ = try literal()

            default:
                if atom().isEmpty { remaining = remaining.dropFirst() }
            }
            return Array(start.dropLast(remaining.count))
        }
    }
#endif
