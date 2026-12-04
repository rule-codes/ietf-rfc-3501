extension IETF.RFC.`3501`.Response {

    public struct Condition: Sendable, Hashable {

        public let status: IETF.RFC.`3501`.Response.Status

        public let code: IETF.RFC.`3501`.Response.Code?

        public let text: String

        public init(status: IETF.RFC.`3501`.Response.Status, code: IETF.RFC.`3501`.Response.Code?, text: String) {
            self.status = status
            self.code = code
            self.text = text
        }
    }
}
