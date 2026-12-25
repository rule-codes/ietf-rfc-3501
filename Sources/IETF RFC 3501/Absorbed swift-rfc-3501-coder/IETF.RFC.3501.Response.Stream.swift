#if Coder
    extension IETF.RFC.`3501`.Response {

        public struct Stream: Sendable {

            var buffer: [UInt8]

            var start: Int

            var line: Int

            var searched: Int

            public init() {
                self.buffer = []
                self.start = 0
                self.line = 0
                self.searched = 0
            }
        }
    }

    extension IETF.RFC.`3501`.Response.Stream: Swift.Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.buffer[lhs.start...] == rhs.buffer[rhs.start...]
        }
    }

    extension IETF.RFC.`3501`.Response.Stream: Swift.Hashable {
        public func hash(into hasher: inout Hasher) {
            hasher.combine(buffer[start...])
        }
    }
#endif
