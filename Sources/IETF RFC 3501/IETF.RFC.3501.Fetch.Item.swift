public import Byte

extension IETF.RFC.`3501`.Fetch {

    public enum Item: Sendable, Hashable {

        case uid(UInt32)

        case flags([String])

        case internalDate(IETF.RFC.`3501`.Date.Time)

        case rfc822Size(UInt32)

        case body(IETF.RFC.`3501`.Fetch.Section, origin: UInt32?, data: [Byte]?)

        case other(String, [Byte])
    }
}
