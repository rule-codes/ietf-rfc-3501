extension IETF.RFC.`3501`.Search {

    public indirect enum Key: Sendable, Hashable {

        case all

        case from(String)

        case to(String)

        case subject(String)

        case body(String)

        case text(String)

        case header(String, String)

        case since(IETF.RFC.`3501`.Date)

        case before(IETF.RFC.`3501`.Date)

        case on(IETF.RFC.`3501`.Date)

        case uid(IETF.RFC.`3501`.SequenceSet)

        case larger(UInt32)

        case smaller(UInt32)

        case not(IETF.RFC.`3501`.Search.Key)

        case or(IETF.RFC.`3501`.Search.Key, IETF.RFC.`3501`.Search.Key)

        case and([IETF.RFC.`3501`.Search.Key])
    }
}
