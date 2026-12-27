#if Coder
    import Byte
    import IETF_RFC_3501
    import Testing

    extension IETF.RFC.`3501`.Body {
        @Suite struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension IETF.RFC.`3501`.Body.Test.Unit {
        @Test func `nested attachment preserves type and filename`() throws {
            let body = try IETF.RFC.`3501`.Body(
                binary: [Byte](
                    utf8:
                        #"(("TEXT" "PLAIN" NIL NIL NIL "7BIT" 4 1)("APPLICATION" "OCTET-STREAM" NIL NIL NIL "BASE64" 8 NIL ("ATTACHMENT" ("FILENAME" "invoice.PDF"))) "MIXED")"#
                )
            )
            #expect(body.type == "multipart")
            #expect(body.parts.count == 2)
            #expect(body.parts.last?.parameters["filename"] == "invoice.PDF")
        }
        @Test func `an attached message holds its own body as a part`() throws {
            let body = try IETF.RFC.`3501`.Body(
                binary: [Byte](utf8: #"("MESSAGE" "RFC822" NIL NIL NIL "7BIT" 90 NIL ("TEXT" "PLAIN" NIL NIL NIL "7BIT" 4 1) 5)"#)
            )
            #expect(body.type == "message")
            #expect(body.parts.map(\.type) == ["text"])
        }
        @Test func `a disposition parameter replaces the body parameter of the same name`() throws {
            let body = try IETF.RFC.`3501`.Body(
                binary: [Byte](utf8: #"("APPLICATION" "PDF" ("NAME" "a.pdf") NIL NIL "BASE64" 8 NIL ("ATTACHMENT" ("NAME" "b.pdf")))"#)
            )
            #expect(body.parameters == ["name": "b.pdf"])
        }
        @Test func `a subject containing PDF is not a PDF part`() throws {
            let body = try IETF.RFC.`3501`.Body(
                binary: [Byte](utf8: #"("TEXT" "PLAIN" NIL NIL "invoice.pdf" "7BIT" 4 1)"#)
            )
            #expect(body.type == "text")
            #expect(body.parameters.isEmpty)
        }
    }

    extension IETF.RFC.`3501`.Body.Test.`Edge Case` {
        @Test func `truncated structure fails`() {
            #expect(throws: IETF.RFC.`3501`.Response.Error.self) {
                _ = try IETF.RFC.`3501`.Body(binary: [Byte](utf8: #"("APPLICATION" "PDF""#))
            }
        }
    }

    extension IETF.RFC.`3501`.Body.Test {
        static func parse(_ text: String) throws(IETF.RFC.`3501`.Response.Error) -> IETF.RFC.`3501`.Body {
            try IETF.RFC.`3501`.Body(binary: [Byte](utf8: text))
        }

        static let plain = #"("TEXT" "PLAIN" NIL NIL NIL "7BIT" 4 1)"#

        static func nested(_ depth: Int) -> String {
            String(repeating: "(", count: depth) + plain + String(repeating: #" "MIXED")"#, count: depth)
        }
    }

    extension IETF.RFC.`3501`.Body.Test.Unit {
        @Test func `a multipart body keeps its parameters and skips its extension data`() throws {
            let body = try IETF.RFC.`3501`.Body.Test.parse(
                #"(\#(IETF.RFC.`3501`.Body.Test.plain) "MIXED" ("BOUNDARY" "x") ("INLINE" NIL) "en" {3}\#r\#na b)"#
            )
            #expect(body.type == "multipart")
            #expect(body.subtype == "mixed")
            #expect(body.parameters == ["boundary": "x"])
            #expect(body.parts.map(\.subtype) == ["plain"])
        }
        @Test func `extra spaces between parts are read over`() throws {
            let plain = IETF.RFC.`3501`.Body.Test.plain
            let body = try IETF.RFC.`3501`.Body.Test.parse(#"(  \#(plain)  \#(plain)  "MIXED"  ("A" "1"  "B" "2" )  NIL  NIL  )  "#)
            #expect(body.parts.count == 2)
            #expect(body.parameters == ["a": "1", "b": "2"])
        }
        @Test func `a part with a checksum and no disposition keeps its parameters`() throws {
            let body = try IETF.RFC.`3501`.Body.Test.parse(#"("TEXT" "PLAIN" ("CHARSET" "utf-8") NIL NIL "7BIT" 4 1 "md5" NIL NIL)"#)
            #expect(body.parameters == ["charset": "utf-8"])
        }
        @Test func `a part may end after its checksum`() throws {
            let body = try IETF.RFC.`3501`.Body.Test.parse(#"("TEXT" "PLAIN" ("CHARSET" "utf-8") NIL NIL "7BIT" 4 1 "md5")"#)
            #expect(body.parameters == ["charset": "utf-8"])
        }
        @Test func `spaces before a disposition are read over`() throws {
            let body = try IETF.RFC.`3501`.Body.Test.parse(#"("TEXT" "PLAIN" NIL NIL NIL "7BIT" 4 1  NIL  ("INLINE" ("A" "1"))  )"#)
            #expect(body.parameters == ["a": "1"])
        }
        @Test func `only an attached message holds a body`() throws {
            #expect(try IETF.RFC.`3501`.Body.Test.parse(#"("MESSAGE" "PARTIAL" NIL NIL NIL "7BIT" 90)"#).parts.isEmpty)
            #expect(try IETF.RFC.`3501`.Body.Test.parse(#"("APPLICATION" "RFC822" NIL NIL NIL "7BIT" 90)"#).parts.isEmpty)
        }
    }

    extension IETF.RFC.`3501`.Body.Test.`Edge Case` {
        @Test func `parts nest up to 63 deep`() throws {
            #expect(try IETF.RFC.`3501`.Body.Test.parse(IETF.RFC.`3501`.Body.Test.nested(63)).type == "multipart")
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("body nesting limit")) {
                try IETF.RFC.`3501`.Body.Test.parse(IETF.RFC.`3501`.Body.Test.nested(64))
            }
        }
        @Test func `an attached message that ends before its envelope is refused`() {
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("missing value")) {
                try IETF.RFC.`3501`.Body.Test.parse(#"("MESSAGE" "RFC822" NIL NIL NIL "7BIT" 90 "#)
            }
        }
        @Test(arguments: ["", "\r\n", "\n"])
        func `a structure that ends in its extension data is refused`(ending: String) {
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("unterminated body structure")) {
                try IETF.RFC.`3501`.Body.Test.parse(#"(\#(IETF.RFC.`3501`.Body.Test.plain) "MIXED" NIL NIL"# + ending)
            }
        }
        @Test func `a structure with a wrong part is refused`() {
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("trailing body structure")) {
                try IETF.RFC.`3501`.Body.Test.parse(IETF.RFC.`3501`.Body.Test.plain + " x")
            }
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("missing body string")) {
                try IETF.RFC.`3501`.Body.Test.parse(#"(NIL "PLAIN" NIL NIL NIL "7BIT" 4 1)"#)
            }
            #expect(throws: IETF.RFC.`3501`.Response.Error.malformed("invalid body parameters")) {
                try IETF.RFC.`3501`.Body.Test.parse(#"("TEXT" "PLAIN" "x" NIL NIL "7BIT" 4 1)"#)
            }
        }
    }
#endif
