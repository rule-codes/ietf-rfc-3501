#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_3501
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.3501.Response.Stream.append(_:) keeps one buffer`() {
            let bytes: [Byte] = [Byte(bitPattern: 0x2A)]
            Self.record("IETF.RFC.`3501`.Response.Stream.append(_:)", expected: 1) {
                var stream = IETF.RFC.`3501`.Response.Stream()
                stream.append(bytes)
                Benchmark.consume(stream.next())
            }
        }
    }
#endif
