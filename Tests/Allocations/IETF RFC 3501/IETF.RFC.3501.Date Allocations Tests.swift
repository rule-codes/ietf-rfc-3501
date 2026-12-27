#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3501
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.3501.Date.init(year:month:day:) makes no allocation`() {
            Self.record("IETF.RFC.`3501`.Date.init(year:month:day:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3501`.Date(year: 1996, month: .july, day: 17))
            }
        }

        @Test
        func `IETF.RFC.3501.Date.< makes no allocation`() {
            let earlier = IETF.RFC.`3501`.Date(year: 1996, month: .july, day: 17)
            let later = IETF.RFC.`3501`.Date(year: 1996, month: .july, day: 18)
            Self.record("IETF.RFC.`3501`.Date.<(_:_:)", expected: 0) {
                Benchmark.consume(earlier < later)
            }
        }

        @Test
        func `IETF.RFC.3501.Date.Month.init(clamping:) makes no allocation`() {
            Self.record("IETF.RFC.`3501`.Date.Month.init(clamping:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3501`.Date.Month(clamping: 7))
            }
        }

        @Test
        func `IETF.RFC.3501.Date.Time.init(date:hour:minute:second:zone:) makes no allocation`() {
            let date = IETF.RFC.`3501`.Date(year: 1996, month: .july, day: 17)
            Self.record("IETF.RFC.`3501`.Date.Time.init(date:hour:minute:second:zone:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3501`.Date.Time(date: date, hour: 2, minute: 44, second: 25, zone: -700))
            }
        }

        @Test
        func `IETF.RFC.3501.Date.Time.init(parsing:) makes no allocation`() {
            Self.record("IETF.RFC.`3501`.Date.Time.init(parsing:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3501`.Date.Time(parsing: "17-Jul-1996 02:44:25 -0700"))
            }
        }

        @Test
        func `IETF.RFC.3501.Date.Time.description keeps one string`() {
            let time = IETF.RFC.`3501`.Date.Time(date: .init(year: 1996, month: .july, day: 17), hour: 2, minute: 44, second: 25, zone: -700)
            Self.record("IETF.RFC.`3501`.Date.Time.description", expected: 1) {
                Benchmark.consume(time.description)
            }
        }

        @Test
        func `IETF.RFC.3501.Body.init(type:subtype:parameters:parts:) makes no allocation`() {
            Self.record("IETF.RFC.`3501`.Body.init(type:subtype:parameters:parts:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3501`.Body(type: "text", subtype: "plain", parameters: [:], parts: []))
            }
        }
    }
#endif
