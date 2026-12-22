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
#endif
