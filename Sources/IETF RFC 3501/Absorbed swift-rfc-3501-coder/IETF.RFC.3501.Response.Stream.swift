#if Coder
    extension IETF.RFC.`3501`.Response {

        public struct Stream: Sendable {

            var buffer: [UInt8]

            public init() {
                self.buffer = []
            }
        }
    }

    extension IETF.RFC.`3501`.Response.Stream: Swift.Equatable {}
    extension IETF.RFC.`3501`.Response.Stream: Swift.Hashable {}
#endif
