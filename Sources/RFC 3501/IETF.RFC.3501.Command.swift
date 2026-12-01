extension IETF.RFC.`3501` {

    public enum Command: Sendable, Hashable {

        case capability

        case noop

        case logout

        case login(user: String, password: String)

        case list(reference: String, pattern: String)

        case examine(IETF.RFC.`3501`.Mailbox)

        case search(uid: Bool, [IETF.RFC.`3501`.Search.Key])

        case fetch(uid: Bool, IETF.RFC.`3501`.SequenceSet, [IETF.RFC.`3501`.Fetch.Attribute])
    }
}
