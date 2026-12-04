extension IETF.RFC.`3501`.SequenceSet {

    public init(_ numbers: [UInt32]) {
        self.init(ranges: numbers.map { IETF.RFC.`3501`.SequenceSet.Range(lower: $0, upper: $0) })
    }

    public static let all = IETF.RFC.`3501`.SequenceSet(ranges: [IETF.RFC.`3501`.SequenceSet.Range(lower: 1, upper: nil)])
}
