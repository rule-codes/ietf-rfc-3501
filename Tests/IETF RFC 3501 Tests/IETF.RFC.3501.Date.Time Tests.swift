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
