extension IETF.RFC.`3501`.Response {

    public enum Error: Swift.Error, Sendable, Equatable {

        case malformed(String)
        case expected(UInt8, at: Int)
        case expectedNumber(at: Int)
        case expectedString(at: Int)
    }
}

extension IETF.RFC.`3501`.Response.Error: Swift.Hashable {}
