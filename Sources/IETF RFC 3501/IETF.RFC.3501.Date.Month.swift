extension IETF.RFC.`3501`.Date {

    /// A month of `date-month` (RFC 3501, section 9), numbered from 1 for January.
    public enum Month: Int, Sendable, Hashable, CaseIterable {
        case january = 1
        case february
        case march
        case april
        case may
        case june
        case july
        case august
        case september
        case october
        case november
        case december
    }
}

extension IETF.RFC.`3501`.Date.Month {

    /// The month numbered `number`, with a number below 1 taken as January and one above 12 as December.
    public init(clamping number: some BinaryInteger) {
        switch number {
        case ..<1: self = .january
        case 12...: self = .december
        default: self = Self.allCases[Int(number) - 1]
        }
    }
}

extension IETF.RFC.`3501`.Date.Month {

    /// The month as `date-month` spells it: `Jan`, `Feb`, … `Dec`.
    public var abbreviation: String {
        switch self {
        case .january: "Jan"
        case .february: "Feb"
        case .march: "Mar"
        case .april: "Apr"
        case .may: "May"
        case .june: "Jun"
        case .july: "Jul"
        case .august: "Aug"
        case .september: "Sep"
        case .october: "Oct"
        case .november: "Nov"
        case .december: "Dec"
        }
    }
}
