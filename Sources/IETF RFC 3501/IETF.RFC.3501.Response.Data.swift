extension IETF.RFC.`3501`.Response {

    public enum Data: Sendable, Hashable {

        case condition(IETF.RFC.`3501`.Response.Condition)

        case capability([String])

        case list(IETF.RFC.`3501`.Response.List)

        case flags([String])

        case exists(UInt32)

        case recent(UInt32)

        case expunge(UInt32)

        case search([UInt32])

        case fetch(UInt32, [IETF.RFC.`3501`.Fetch.Item])

        case other(String)
    }
}
