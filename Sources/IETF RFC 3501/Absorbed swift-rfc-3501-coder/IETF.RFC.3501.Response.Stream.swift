#if Coder
    import Byte

    extension IETF.RFC.`3501`.Response {

        public struct Stream: Sendable {

            var buffer: [Byte]

            var start: Int

            var line: UInt

            var searched: UInt

            public init() {
                self.buffer = []
                self.start = 0
                self.line = 0
                self.searched = 0
            }
        }
    }

    extension IETF.RFC.`3501`.Response.Stream {

        var unread: ArraySlice<Byte> { buffer.dropFirst(start) }

        func unread(from offset: UInt) -> ArraySlice<Byte> {
            unread.dropFirst(Int(clamping: offset))
        }
    }

    extension IETF.RFC.`3501`.Response.Stream: Swift.Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.unread == rhs.unread
        }
    }

    extension IETF.RFC.`3501`.Response.Stream: Swift.Hashable {
        public func hash(into hasher: inout Hasher) {
            hasher.combine(unread)
        }
    }
#endif
