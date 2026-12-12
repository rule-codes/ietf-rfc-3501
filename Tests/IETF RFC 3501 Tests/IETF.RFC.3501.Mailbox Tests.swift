import IETF_RFC_3501
import Testing

enum `IETF.RFC.3501.Mailbox Tests` {}

extension `IETF.RFC.3501.Mailbox Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}
    }
}

extension `IETF.RFC.3501.Mailbox Tests`.Test.Unit {

    @Test
    func `a mailbox describes itself by its name`() {
        #expect(IETF.RFC.`3501`.Mailbox(rawValue: "Archive/2026").description == "Archive/2026")
        #expect(IETF.RFC.`3501`.Mailbox.inbox.description == "INBOX")
    }
}
