extension IETF.RFC.`3501` {

    public enum Response: Sendable, Hashable {

        case tagged(IETF.RFC.`3501`.Tag, IETF.RFC.`3501`.Response.Condition)

        case untagged(IETF.RFC.`3501`.Response.Data)

        case continuation(String)
    }
}
