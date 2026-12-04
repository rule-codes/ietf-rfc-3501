extension IETF.RFC.`3501`.Command {

    public enum Error: Swift.Error, Sendable, Equatable {

        case unquotable(String)
    }
}
