#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_3501
    import Testing

    extension Allocations {
        @Test
        func `[Byte].init(_:tag:) keeps one array of bytes`() {
            let command = IETF.RFC.`3501`.Command.capability
            let tag = IETF.RFC.`3501`.Tag(rawValue: "A")
            Self.record("[Byte].init(_:tag:)", expected: 1) {
                do throws(IETF.RFC.`3501`.Command.Error) {
                    Benchmark.consume(try [Byte](command, tag: tag))
                } catch {}
            }
        }
    }
#endif
