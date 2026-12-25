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
            buffer.append(contentsOf: bytes.lazy.map(\.bitPattern))
        }

        public mutating func next() -> [Byte]? {
            guard let end = end() else { return nil }
            let response = buffer[start..<end].map(Byte.init(bitPattern:))
            start = end
            line = end
            searched = end
            return response
        }

        mutating func discard() {
            guard start > 0, start >= buffer.count - start else { return }
            buffer.removeFirst(start)
            line -= start
            searched -= start
            start = 0
        }

        mutating func end() -> Int? {
            while searched < buffer.count {
                guard let lineFeed = buffer[searched...].firstIndex(of: 0x0A) else {
                    searched = buffer.count
                    return nil
                }
                let lineEnd = lineFeed > line && buffer[lineFeed - 1] == 0x0D ? lineFeed - 1 : lineFeed
                guard let count = Self.literal(buffer[line..<lineEnd]) else { return lineFeed + 1 }
                let (literalEnd, overflow) = (lineFeed + 1).addingReportingOverflow(count)
                line = overflow ? .max : literalEnd
                searched = line
            }
            return nil
        }

        static func literal(_ line: ArraySlice<UInt8>) -> Int? {
            guard line.last == 0x7D, let open = line.lastIndex(of: 0x7B) else { return nil }
            let inner = line[(open + 1)..<(line.endIndex - 1)]
            let digits = inner.last == 0x2B ? inner.dropLast() : inner
            guard !digits.isEmpty, digits.allSatisfy({ $0 >= 0x30 && $0 <= 0x39 }) else { return nil }
            return Int(String(decoding: digits, as: UTF8.self))
        }
    }
#endif
