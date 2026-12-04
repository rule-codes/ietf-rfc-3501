extension IETF.RFC.`3501` {

    public struct SequenceSet: Sendable, Hashable {

        public let ranges: [IETF.RFC.`3501`.SequenceSet.Range]

        public init(ranges: [IETF.RFC.`3501`.SequenceSet.Range]) {
            self.ranges = ranges
        }
    }
}
