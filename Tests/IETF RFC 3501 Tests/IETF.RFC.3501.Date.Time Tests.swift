import IETF_RFC_3501
import Testing

enum `IETF.RFC.3501.Date.Time Tests` {}

extension `IETF.RFC.3501.Date.Time Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}
    }
}

extension `IETF.RFC.3501.Date.Time Tests`.Test.Unit {

    @Test(arguments: [" 8-Oct-2026 23:30:00 -0100", "17-Jan-2025 04:05:06 +0530"])
    func `a date-time prints as it was parsed`(text: String) {
        #expect(IETF.RFC.`3501`.Date.Time(parsing: text)?.description == text)
    }

    @Test
    func `a date-time reads its zone in minutes`() {
        #expect(IETF.RFC.`3501`.Date.Time(parsing: " 8-Oct-2026 23:30:00 -0100")?.zone == -60)
    }

    @Test
    func `text that is no date-time does not parse`() {
        #expect(IETF.RFC.`3501`.Date.Time(parsing: "yesterday") == nil)
    }
}

extension `IETF.RFC.3501.Date.Time Tests`.Test.Unit {

    @Test(arguments: ["1-apr-2026 1:2:3 +0000", "  1-APR-2026  1:2:3  +0000", "01-Apr-2026 01:02:03 -0000"])
    func `a date-time reads any case and extra spaces`(text: String) {
        #expect(IETF.RFC.`3501`.Date.Time(parsing: text)?.description == " 1-Apr-2026 01:02:03 +0000")
    }

    @Test
    func `a date-time reads every month`() {
        for month in IETF.RFC.`3501`.Date.Month.allCases {
            #expect(IETF.RFC.`3501`.Date.Time(parsing: "9-\(month.abbreviation)-2026 09:39:59 +0959")?.date == .init(year: 2026, month: month, day: 9))
        }
    }

    @Test
    func `a date-time reads fields of up to 18 digits`() {
        let nines = String(repeating: "9", count: 18)

        #expect(IETF.RFC.`3501`.Date.Time(parsing: "1-Jan-\(nines) 00:00:00 +0000")?.date.year == 999_999_999_999_999_999)
        #expect(IETF.RFC.`3501`.Date.Time(parsing: "1-Jan-0\(nines) 00:00:00 +0000") == nil)
    }

    @Test
    func `the smallest zone prints`() {
        let time = IETF.RFC.`3501`.Date.Time(date: .init(year: 2026, month: .may, day: 1), hour: 0, minute: 0, second: 0, zone: Int.min)
        let minutes = Int.min.magnitude

        #expect(time.description == " 1-May-2026 00:00:00 -\(minutes / 60)0\(minutes % 60)")
    }

    @Test(arguments: [
        "",
        "1",
        "-Jan-2026 00:00:00 +0000",
        "x-Jan-2026 00:00:00 +0000",
        "1 Jan-2026 00:00:00 +0000",
        "1-Foo-2026 00:00:00 +0000",
        "1-January-2026 00:00:00 +0000",
        "1-Jan-x 00:00:00 +0000",
        "1-Jan-2026 00-00:00 +0000",
        "1-Jan-2026 00:00-00 +0000",
        "1-Jan-2026 00:00:00",
        "1-Jan-2026 00:00:00 ",
        "1-Jan-2026 00:00:00 0000",
        "1-Jan-2026 00:00:00 +000",
        "1-Jan-2026 00:00:00 +00000",
        "1-Jan-2026 00:00:00 +00x0",
    ])
    func `a date-time with a wrong part does not parse`(text: String) {
        #expect(IETF.RFC.`3501`.Date.Time(parsing: text) == nil)
    }
}
