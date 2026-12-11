#if Coder
    extension IETF.RFC.`3501`.Mailbox {

        func serialized() throws(IETF.RFC.`3501`.Command.Error) -> String {
            try IETF.RFC.`3501`.Grammar.astring(self.rawValue)
        }
    }
#endif
