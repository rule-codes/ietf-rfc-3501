#if Coder
    extension IETF.RFC.`3501`.Response {

        public struct Stream: Sendable {

            var buffer: [UInt8]

            public init() {
                self.buffer = []
            }
        }
    }
#endif
