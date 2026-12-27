import IETF_RFC_3501
import Testing

@Suite
struct `IETF.RFC.3501.Date Tests` {

    @Test
    func `dates are ordered by year, then month, then day`() {
        let dates: [IETF.RFC.`3501`.Date] = [
            .init(year: Int.min, month: .december, day: Int.max),
            .init(year: 2025, month: .december, day: 31),
            .init(year: 2026, month: .april, day: 30),
            .init(year: 2026, month: .august, day: 1),
            .init(year: 2026, month: .august, day: 2),
            .init(year: Int.max, month: .january, day: Int.min),
        ]

        #expect(dates.reversed().sorted() == dates)
        #expect(zip(dates, dates.dropFirst()).allSatisfy(<))
        #expect(!zip(dates, dates).contains(where: <))
    }
}
