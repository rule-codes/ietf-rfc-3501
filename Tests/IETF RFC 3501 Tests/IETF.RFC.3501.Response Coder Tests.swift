#if Coder
    import Byte
    import IETF_RFC_3501
    import Testing

    extension IETF.RFC.`3501`.Response {

        @Suite
        struct Test {

            @Suite
            struct Unit {}

            @Suite
            struct `Edge Case` {}

            static func parse(_ text: String) throws(IETF.RFC.`3501`.Response.Error) -> IETF.RFC.`3501`.Response {
                try IETF.RFC.`3501`.Response(binary: [Byte](utf8: text))
            }

            static func responses(_ chunks: [String]) -> [String] {
                var stream = IETF.RFC.`3501`.Response.Stream()
                var responses: [String] = []
                for chunk in chunks {
                    stream.append([Byte](utf8: chunk))
                    while let response = stream.next() {
                        responses.append(String(decoding: response.map(\.bitPattern), as: UTF8.self))
                    }
                }
                return responses
            }
        }
    }

    extension IETF.RFC.`3501`.Response.Test.Unit {

        @Test
        func `a greeting with a capability code parses`() throws {
            let response = try IETF.RFC.`3501`.Response.Test.parse("* OK [CAPABILITY IMAP4rev1 IDLE] ready\r\n")

            #expect(response == .untagged(.condition(.init(status: .ok, code: .capability(["IMAP4rev1", "IDLE"]), text: "ready"))))
        }

        @Test
        func `an untagged capability response lists its capabilities`() throws {
            let response = try IETF.RFC.`3501`.Response.Test.parse("* CAPABILITY IMAP4rev1 IDLE\r\n")

            #expect(response == .untagged(.capability(["IMAP4rev1", "IDLE"])))
        }

        @Test
        func `a response in a slice of a larger buffer parses`() throws {
            let buffer = [Byte](utf8: "x* 23 EXISTS\r\n")

            #expect(try IETF.RFC.`3501`.Response(binary: buffer.dropFirst()) == .untagged(.exists(23)))
        }

        @Test
        func `a tagged completion parses`() throws {
            #expect(
                try IETF.RFC.`3501`.Response.Test.parse("A1 OK [READ-ONLY] EXAMINE completed\r\n")
                    == .tagged(.init(rawValue: "A1"), .init(status: .ok, code: .readOnly, text: "EXAMINE completed"))
            )
            #expect(
                try IETF.RFC.`3501`.Response.Test.parse("A2 NO login failed\r\n")
                    == .tagged(.init(rawValue: "A2"), .init(status: .no, code: nil, text: "login failed"))
            )
        }

        @Test
        func `mailbox data parses`() throws {
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* 23 EXISTS\r\n") == .untagged(.exists(23)))
            #expect(
                try IETF.RFC.`3501`.Response.Test.parse("* OK [UIDVALIDITY 3857529045] UIDs valid\r\n")
                    == .untagged(.condition(.init(status: .ok, code: .uidValidity(3_857_529_045), text: "UIDs valid")))
            )
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* FLAGS (\\Answered \\Seen)\r\n") == .untagged(.flags(["\\Answered", "\\Seen"])))
        }

        @Test
        func `list responses parse quoted and atom mailboxes`() throws {
            #expect(
                try IETF.RFC.`3501`.Response.Test.parse("* LIST (\\HasNoChildren) \"/\" \"Sent Messages\"\r\n")
                    == .untagged(.list(.init(attributes: ["\\HasNoChildren"], delimiter: "/", mailbox: .init(rawValue: "Sent Messages"))))
            )
            #expect(
                try IETF.RFC.`3501`.Response.Test.parse("* LIST () NIL INBOX\r\n")
                    == .untagged(.list(.init(attributes: [], delimiter: nil, mailbox: .inbox)))
            )
        }

        @Test
        func `search results parse`() throws {
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* SEARCH 2 84 882\r\n") == .untagged(.search([2, 84, 882])))
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* SEARCH\r\n") == .untagged(.search([])))
        }

        @Test
        func `a fetch with a literal body parses`() throws {
            let response = try IETF.RFC.`3501`.Response.Test.parse("* 12 FETCH (UID 4827 RFC822.SIZE 12 BODY[] {12}\r\nSubject: x\r\n FLAGS (\\Seen))\r\n")

            #expect(
                response
                    == .untagged(
                        .fetch(
                            12,
                            [
                                .uid(4827),
                                .rfc822Size(12),
                                .body(.whole, origin: nil, data: [Byte](utf8: "Subject: x\r\n")),
                                .flags(["\\Seen"]),
                            ]
                        )
                    )
            )
        }

        @Test
        func `a header fields section and an origin parse`() throws {
            let response = try IETF.RFC.`3501`.Response.Test.parse("* 1 FETCH (BODY[HEADER.FIELDS (FROM SUBJECT)]<0> \"From: a\")\r\n")

            #expect(response == .untagged(.fetch(1, [.body(.headerFields(["FROM", "SUBJECT"]), origin: 0, data: [Byte](utf8: "From: a"))])))
        }

        @Test
        func `unknown fetch items are kept raw`() throws {
            let response = try IETF.RFC.`3501`.Response.Test.parse("* 1 FETCH (ENVELOPE (NIL \"subject\" ((NIL NIL \"a\" \"b\"))) UID 3)\r\n")

            #expect(
                response
                    == .untagged(
                        .fetch(
                            1,
                            [
                                .other("ENVELOPE", [Byte](utf8: "(NIL \"subject\" ((NIL NIL \"a\" \"b\")))")),
                                .uid(3),
                            ]
                        )
                    )
            )
        }

        @Test
        func `a continuation request parses`() throws {
            #expect(try IETF.RFC.`3501`.Response.Test.parse("+ Ready for literal data\r\n") == .continuation("Ready for literal data"))
        }

        @Test
        func `the stream frames responses across chunks and literals`() {
            let responses = IETF.RFC.`3501`.Response.Test.responses([
                "* 1 EXISTS\r\n* 1 FETCH (BODY[] {5}\r\nab",
                "\r\nc)\r\nA1 OK",
                " done\r\n",
            ])

            #expect(responses == ["* 1 EXISTS\r\n", "* 1 FETCH (BODY[] {5}\r\nab\r\nc)\r\n", "A1 OK done\r\n"])
        }
    }

    extension IETF.RFC.`3501`.Response.Test.`Edge Case` {

        @Test
        func `the stream frames the same responses when fed one byte at a time`() {
            let expected = ["* 1 FETCH (BODY[] {5}\r\nab\r\nc BODY[1] {2}\r\n\r\n)\r\n", "* 2 EXISTS\r\n", "A1 OK done\r\n"]

            let responses = IETF.RFC.`3501`.Response.Test.responses(expected.joined().utf8.map { String(decoding: [$0], as: UTF8.self) })

            #expect(responses == expected)
        }

        @Test
        func `streams with the same unread bytes are equal`() {
            var read = IETF.RFC.`3501`.Response.Stream()
            read.append([Byte](utf8: "* 1 EXISTS\r\n* 2 EXI"))
            _ = read.next()
            var fresh = IETF.RFC.`3501`.Response.Stream()
            fresh.append([Byte](utf8: "* 2 EXI"))

            #expect(read == fresh)
            #expect(read.hashValue == fresh.hashValue)
        }

        @Test
        func `an incomplete response stays in the stream`() {
            #expect(IETF.RFC.`3501`.Response.Test.responses(["* 1 FETCH (BODY[] {10}\r\nabc"]).isEmpty)
        }

        @Test
        func `a literal longer than the response is refused`() {
            #expect(throws: IETF.RFC.`3501`.Response.Error.self) {
                try IETF.RFC.`3501`.Response.Test.parse("* 1 FETCH (BODY[] {50}\r\nshort)\r\n")
            }
        }

        @Test
        func `an unknown status is refused`() {
            #expect(throws: IETF.RFC.`3501`.Response.Error.self) {
                try IETF.RFC.`3501`.Response.Test.parse("A1 MAYBE\r\n")
            }
        }

        @Test
        func `unknown untagged data is kept as text`() throws {
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* ID NIL\r\n") == .untagged(.other("ID NIL")))
        }
    }

    extension IETF.RFC.`3501`.Response.Test.`Edge Case` {
        @Test func `invalid identifiers are not silently dropped`() {
            #expect(throws: IETF.RFC.`3501`.Response.Error.self) {
                _ = try IETF.RFC.`3501`.Response(binary: [Byte](utf8: "* SEARCH 1 broken 2\r\n"))
            }
        }
    }

    extension IETF.RFC.`3501`.Response.Test.Unit {

        @Test
        func `every status parses in any case`() throws {
            let statuses: [(String, IETF.RFC.`3501`.Response.Status)] = [("ok", .ok), ("No", .no), ("BAD", .bad), ("PREAUTH", .preauth), ("BYE", .bye)]
            for (word, status) in statuses {
                #expect(try IETF.RFC.`3501`.Response.Test.parse("* \(word)  text\r\n") == .untagged(.condition(.init(status: status, code: nil, text: "text"))))
            }
        }

        @Test
        func `every response code parses`() throws {
            let codes: [(String, IETF.RFC.`3501`.Response.Code)] = [
                ("ALERT", .alert), ("READ-WRITE", .readWrite), ("UIDNEXT 4392", .uidNext(4392)), ("UNSEEN  12", .unseen(12)),
                ("TRYCREATE", .other("TRYCREATE")), ("BADCHARSET (UTF-8)", .other("BADCHARSET (UTF-8)")),
                ("UIDVALIDITY 1 more", .uidValidity(1)),
            ]
            for (text, code) in codes {
                #expect(try IETF.RFC.`3501`.Response.Test.parse("* OK [\(text)]  done\r\n") == .untagged(.condition(.init(status: .ok, code: code, text: "done"))))
            }
        }

        @Test
        func `message counts parse`() throws {
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* 0 EXISTS\r\n") == .untagged(.exists(0)))
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* 5 RECENT\r\n") == .untagged(.recent(5)))
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* 9 EXPUNGE\r\n") == .untagged(.expunge(9)))
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* 3 VANISHED x\r\n") == .untagged(.other("3 VANISHED  x")))
        }

        @Test
        func `extra spaces in lists are read over`() throws {
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* FLAGS  (  \\Seen  \\Draft  )\r\n") == .untagged(.flags(["\\Seen", "\\Draft"])))
            #expect(try IETF.RFC.`3501`.Response.Test.parse("* 1 FETCH  (  UID 3  FLAGS ()  )\r\n") == .untagged(.fetch(1, [.uid(3), .flags([])])))
        }

        @Test
        func `a fetch parses its date, sections and absent data`() throws {
            let response = try IETF.RFC.`3501`.Response.Test.parse(
                "* 1 FETCH (INTERNALDATE \"17-Jul-1996 02:44:25 -0700\" BODY[HEADER] NIL BODY[TEXT] \"t\" BODY.PEEK[HEADER.FIELDS  (TO)] \"\" BODY (NIL))\r\n"
            )
            let time = IETF.RFC.`3501`.Date.Time(date: .init(year: 1996, month: .july, day: 17), hour: 2, minute: 44, second: 25, zone: -420)

            #expect(
                response
                    == .untagged(
                        .fetch(
                            1,
                            [
                                .internalDate(time),
                                .body(.header, origin: nil, data: nil),
                                .body(.text, origin: nil, data: [Byte](utf8: "t")),
                                .body(.headerFields(["TO"]), origin: nil, data: []),
                                .other("BODY", [Byte](utf8: "(NIL)")),
                            ]
                        )
                    )
            )
        }

        @Test
        func `a raw value keeps its spaces, escapes and literals`() throws {
            for value in ["(  a  (b) )", #""a \" ) b""#, "{4}\r\n) (x", "[", "x"] {
                #expect(try IETF.RFC.`3501`.Response.Test.parse("* 1 FETCH (X \(value) UID 3)\r\n") == .untagged(.fetch(1, [.other("X", [Byte](utf8: value)), .uid(3)])))
            }
        }

        @Test
        func `a mailbox name may be quoted with escapes or be a literal`() throws {
            for name in [#""a\"\\b""#, "{4}\r\na\"\\b", "{4+}\na\"\\b"] {
                #expect(
                    try IETF.RFC.`3501`.Response.Test.parse("* LSUB () \".\" \(name)\r\n")
                        == .untagged(.list(.init(attributes: [], delimiter: ".", mailbox: .init(rawValue: #"a"\b"#))))
                )
            }
        }

        @Test
        func `a literal may end the response`() throws {
            #expect(
                try IETF.RFC.`3501`.Response.Test.parse("* LIST () NIL {5}\r\nINBOX")
                    == .untagged(.list(.init(attributes: [], delimiter: nil, mailbox: .inbox)))
            )
        }

        @Test
        func `text that is not UTF-8 is repaired`() throws {
            let response = try IETF.RFC.`3501`.Response(binary: [Byte](utf8: "+ a") + [Byte(bitPattern: 0xFF)] + [Byte](utf8: "é\r\n"))

            #expect(response == .continuation("a\u{FFFD}é"))
        }

        @Test
        func `the stream takes a slice`() {
            var stream = IETF.RFC.`3501`.Response.Stream()
            stream.append([Byte](utf8: "x* 1 EXISTS\r\n").dropFirst())

            #expect(stream.next() == [Byte](utf8: "* 1 EXISTS\r\n"))
            #expect(stream.next() == nil)
        }

        @Test
        func `the stream frames literals after a bare line feed and with a plus`() {
            let expected = ["* X {2}\n\n\n)\n", "* X {2+}\r\n\n\n)\r\n", "\n"]

            #expect(IETF.RFC.`3501`.Response.Test.responses([expected.joined()]) == expected)
        }

        @Test
        func `braces that hold no number are no literal`() {
            let expected = ["* X {}\r\n", "* X {a1}\r\n", "* X 1}\r\n", "* X {+}\r\n", "* X {1\r\n"]

            #expect(IETF.RFC.`3501`.Response.Test.responses([expected.joined()]) == expected)
        }
    }

    extension IETF.RFC.`3501`.Response.Test.`Edge Case` {

        @Test
        func `a literal longer than any buffer never completes`() {
            for count in [UInt64(Int64.max), UInt64.max] {
                #expect(IETF.RFC.`3501`.Response.Test.responses(["* 1 EXISTS\r\n", "* X {\(count)}\r\n", "a\r\n", "b\r\n"]) == ["* 1 EXISTS\r\n"])
            }
        }

        @Test
        func `values nest up to 128 deep`() throws {
            func response(_ depth: Int) -> String {
                "* 1 FETCH (X " + String(repeating: "(", count: depth) + "  " + String(repeating: ")", count: depth) + ")\r\n"
            }

            #expect(throws: Never.self) { try IETF.RFC.`3501`.Response.Test.parse(response(128)) }
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("value nesting limit")) {
                try IETF.RFC.`3501`.Response.Test.parse(response(129))
            }
        }

        @Test(
            arguments: [
                ("", .malformed("missing tag")),
                ("A1", .expected(0x20, at: 2)),
                ("*x", .expected(0x20, at: 1)),
                ("* 1 FETCH (X ", .malformed("missing value")),
                ("* 1 FETCH (X (a ", .malformed("missing value")),
                ("* 1 FETCH (UID 1", .malformed("unterminated FETCH")),
                ("* 1 FETCH (UID 1 \r\n", .expected(0x20, at: 17)),
                ("* 1 FETCH (UID x)", .expectedNumber(at: 15)),
                ("* 1 FETCH (UID 4294967296)", .expectedNumber(at: 15)),
                ("* 1 FETCH (BODY[]<0 NIL)", .expected(0x3E, at: 19)),
                ("* 1 FETCH (BODY[1] NIL)", .malformed("unsupported section 1")),
                ("* 1 FETCH (BODY[] x)", .expectedString(at: 19)),
                ("* 1 FETCH (INTERNALDATE \"now\")", .malformed("invalid INTERNALDATE now")),
                ("* FLAGS (a", .malformed("unterminated list")),
                ("* FLAGS (a\r\n", .malformed("unterminated list")),
                ("* FLAGS (a\n", .malformed("unterminated list")),
                ("* LIST () \"a", .expected(0x22, at: 12)),
                ("* LIST () \"\\", .malformed("unterminated quoted string")),
                ("* LIST () {2}\r\na", .malformed("literal runs past the response")),
                ("* SEARCH 0", .malformed("invalid SEARCH identifiers")),
                ("* OK [ALERT", .expected(0x5D, at: 11)),
            ] as [(String, IETF.RFC.`3501`.Response.Error)]
        )
        func `a response with a wrong part is refused at its place`(text: String, error: IETF.RFC.`3501`.Response.Error) {
            #expect(throws: error) {
                try IETF.RFC.`3501`.Response.Test.parse(text)
            }
        }
    }
#endif
