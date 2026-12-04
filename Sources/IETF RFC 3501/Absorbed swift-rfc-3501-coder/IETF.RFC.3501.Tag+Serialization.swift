#if Coder
    extension IETF.RFC.`3501`.Tag {

        /// The tag as a command line writes it: one or more `ASTRING-CHAR` except `+` (RFC 3501, section 9).
        func serialized() throws(IETF.RFC.`3501`.Command.Error) -> String {
            let excluded: Set<UInt8> = [0x28, 0x29, 0x7B, 0x20, 0x25, 0x2A, 0x22, 0x5C, 0x5D, 0x2B]
            let spelling = rawValue
            guard !spelling.isEmpty,
                spelling.utf8.allSatisfy({ $0 > 0x20 && $0 < 0x7F && !excluded.contains($0) })
            else { throw .unquotable("invalid tag") }
            return spelling
        }
    }
#endif
