#if Coder
    import Byte
    import IETF_RFC_3501
    import Testing

    extension `IETF.RFC.3501.Command Tests`.Test {

        @Suite
        struct `Edge Case` {}

        static func line(_ command: IETF.RFC.`3501`.Command) throws(IETF.RFC.`3501`.Command.Error) -> String {
            String(decoding: try [Byte](command, tag: IETF.RFC.`3501`.Tag(rawValue: "A1")).map(\.bitPattern), as: UTF8.self)
        }
    }

    extension `IETF.RFC.3501.Command Tests`.Test.Unit {

        @Test
        func `simple commands carry their tag and end in CRLF`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.capability) == "A1 CAPABILITY\r\n")
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.logout) == "A1 LOGOUT\r\n")
        }

        @Test
        func `login quotes what is not an atom`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.login(user: "me@example.com", password: "abcd-efgh")) == "A1 LOGIN me@example.com abcd-efgh\r\n")
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.login(user: "a b", password: "q\"x")) == "A1 LOGIN \"a b\" \"q\\\"x\"\r\n")
        }

        @Test
        func `list keeps wildcards and quotes an empty reference`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.list(reference: "", pattern: "*")) == "A1 LIST \"\" *\r\n")
        }

        @Test
        func `examine names its mailbox`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.examine(.inbox)) == "A1 EXAMINE INBOX\r\n")
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.examine(IETF.RFC.`3501`.Mailbox(rawValue: "Sent Messages"))) == "A1 EXAMINE \"Sent Messages\"\r\n")
        }

        @Test
        func `a UID search serializes its keys`() throws {
            let line = try `IETF.RFC.3501.Command Tests`.Test.line(
                .search(uid: true, [.from("example.nl"), .since(IETF.RFC.`3501`.Date(year: 2024, month: .march, day: 1)), .not(.larger(1000))])
            )

            #expect(line == "A1 UID SEARCH FROM example.nl SINCE 1-Mar-2024 NOT LARGER 1000\r\n")
        }

        @Test
        func `or and grouped keys serialize`() throws {
            let line = try `IETF.RFC.3501.Command Tests`.Test.line(.search(uid: false, [.or(.from("a"), .and([.to("b"), .subject("c d")]))]))

            #expect(line == "A1 SEARCH OR FROM a (TO b SUBJECT \"c d\")\r\n")
        }

        @Test
        func `a UID fetch serializes its set and attributes`() throws {
            let line = try `IETF.RFC.3501.Command Tests`.Test.line(
                .fetch(
                    uid: true,
                    IETF.RFC.`3501`.SequenceSet(ranges: [.init(lower: 1, upper: 5), .init(lower: 9, upper: 9), .init(lower: 20, upper: nil)]),
                    [.uid, .rfc822Size, .body(.headerFields(["FROM", "SUBJECT"]), peek: true)]
                )
            )

            #expect(line == "A1 UID FETCH 1:5,9,20:* (UID RFC822.SIZE BODY.PEEK[HEADER.FIELDS (FROM SUBJECT)])\r\n")
        }

        @Test
        func `a single fetch attribute has no parentheses`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.fetch(uid: true, IETF.RFC.`3501`.SequenceSet([7]), [.body(.whole, peek: true)])) == "A1 UID FETCH 7 BODY.PEEK[]\r\n")
        }
    }

    extension `IETF.RFC.3501.Command Tests`.Test.`Edge Case` {

        @Test
        func `a value needing a literal is refused`() {
            #expect(throws: IETF.RFC.`3501`.Command.Error.unquotable("café")) {
                try `IETF.RFC.3501.Command Tests`.Test.line(.search(uid: true, [.subject("café")]))
            }
            #expect(throws: IETF.RFC.`3501`.Command.Error.unquotable("a\r\nb")) {
                try `IETF.RFC.3501.Command Tests`.Test.line(.login(user: "a\r\nb", password: "x"))
            }
        }
    }

    extension `IETF.RFC.3501.Command Tests`.Test.`Edge Case` {
        @Test func `header fields cannot inject a second command`() {
            #expect(throws: IETF.RFC.`3501`.Command.Error.self) {
                _ = try [Byte](.fetch(uid: true, IETF.RFC.`3501`.SequenceSet([1]), [.body(.headerFields(["FROM) ]\r\nZ STORE 1 +FLAGS (test)"]), peek: true)]), tag: IETF.RFC.`3501`.Tag(rawValue: "A"))
            }
        }
        @Test func `tags cannot inject a second command`() {
            #expect(throws: IETF.RFC.`3501`.Command.Error.self) {
                _ = try [Byte](.noop, tag: IETF.RFC.`3501`.Tag(rawValue: "A\r\nB"))
            }
        }
    }

    extension `IETF.RFC.3501.Command Tests`.Test.Unit {

        @Test
        func `every search key has its exact form`() throws {
            let day = IETF.RFC.`3501`.Date(year: 2024, month: .march, day: 1)
            let line = try `IETF.RFC.3501.Command Tests`.Test.line(
                .search(
                    uid: false,
                    [
                        .all, .body("a"), .text("b"), .header("X-Id", "c d"), .before(day), .on(day),
                        .uid(IETF.RFC.`3501`.SequenceSet([4, 9])), .smaller(10),
                    ]
                )
            )

            #expect(line == "A1 SEARCH ALL BODY a TEXT b HEADER X-Id \"c d\" BEFORE 1-Mar-2024 ON 1-Mar-2024 UID 4,9 SMALLER 10\r\n")
        }

        @Test
        func `every fetch attribute has its exact form`() throws {
            let line = try `IETF.RFC.3501.Command Tests`.Test.line(
                .fetch(
                    uid: false,
                    .all,
                    [.flags, .internalDate, .envelope, .bodyStructure, .body(.header, peek: false), .body(.text, peek: true)]
                )
            )

            #expect(line == "A1 FETCH 1:* (FLAGS INTERNALDATE ENVELOPE BODYSTRUCTURE BODY[HEADER] BODY.PEEK[TEXT])\r\n")
        }

        @Test
        func `noop has its exact form`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.noop) == "A1 NOOP\r\n")
        }

        @Test
        func `list quotes wildcards in the reference only`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.list(reference: "Work%", pattern: "a%")) == "A1 LIST \"Work%\" a%\r\n")
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.list(reference: "Work", pattern: "")) == "A1 LIST Work \"\"\r\n")
        }

        @Test
        func `control characters are quoted`() throws {
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.login(user: "\u{1F}", password: "\u{7F}")) == "A1 LOGIN \"\u{1F}\" \"\u{7F}\"\r\n")
            #expect(try `IETF.RFC.3501.Command Tests`.Test.line(.login(user: "\u{01}", password: "")) == "A1 LOGIN \"\u{01}\" \"\"\r\n")
        }
    }

    extension `IETF.RFC.3501.Command Tests`.Test.`Edge Case` {

        @Test
        func `a fetch without messages or attributes is refused`() {
            #expect(throws: IETF.RFC.`3501`.Command.Error.unquotable("empty FETCH")) {
                try `IETF.RFC.3501.Command Tests`.Test.line(.fetch(uid: true, IETF.RFC.`3501`.SequenceSet([]), [.uid]))
            }
            #expect(throws: IETF.RFC.`3501`.Command.Error.unquotable("empty FETCH")) {
                try `IETF.RFC.3501.Command Tests`.Test.line(.fetch(uid: true, .all, []))
            }
        }
    }
#endif
