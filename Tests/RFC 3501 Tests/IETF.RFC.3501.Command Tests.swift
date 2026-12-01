import RFC_3501
import Testing

enum `IETF.RFC.3501.Command Tests` {}

extension `IETF.RFC.3501.Command Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}
    }
}

extension `IETF.RFC.3501.Command Tests`.Test.Unit {

    @Test
    func `every command names its kind`() {
        let commands: [IETF.RFC.`3501`.Command] = [
            .capability, .noop, .logout,
            .login(user: "u", password: "p"),
            .list(reference: "", pattern: "*"),
            .examine(.inbox),
            .search(uid: true, [.all]),
            .fetch(uid: true, .all, [.uid]),
        ]

        #expect(Set(commands.map(\.kind)) == Set(IETF.RFC.`3501`.Command.Kind.allCases))
    }

    @Test
    func `a sequence set of numbers holds single ranges`() {
        #expect(IETF.RFC.`3501`.SequenceSet([4, 9]).ranges == [.init(lower: 4, upper: 4), .init(lower: 9, upper: 9)])
        #expect(IETF.RFC.`3501`.SequenceSet.all.ranges == [.init(lower: 1, upper: nil)])
    }
}
