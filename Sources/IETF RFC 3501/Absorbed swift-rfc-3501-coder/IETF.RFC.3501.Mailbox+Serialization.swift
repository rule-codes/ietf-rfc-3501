#if Coder
    extension IETF.RFC.`3501`.Mailbox {

        /// The mailbox as `mailbox` writes it (RFC 3501, section 9): an atom where it can be, else a quoted string.
        func serialized() throws(IETF.RFC.`3501`.Command.Error) -> String {
            try IETF.RFC.`3501`.Grammar.astring(self.rawValue)
        }
    }
#endif
