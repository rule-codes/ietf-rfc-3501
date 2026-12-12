#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3501
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.3501.SequenceSet.init(_:) keeps one array of ranges`() {
            Self.record("IETF.RFC.`3501`.SequenceSet.init(_:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`3501`.SequenceSet([1, 2, 3]))
            }
        }
    }
#endif
