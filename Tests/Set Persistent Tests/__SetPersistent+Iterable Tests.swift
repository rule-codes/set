#if Algebra && Persistent
    import Set_Algebra
    import Set_Persistent
    import Testing

    @Suite
    struct `__SetPersistent+Iterable Tests` {

        private func set(_ members: Swift::Range<Int>) -> Set<Int>.Persistent {
            var set = Set<Int>.Persistent()
            for member in members { set.insert(member) }
            return set
        }

        private func union<S: __SetProtocol & Iterable & Buildable>(_ left: S, _ right: S) -> S
        where S.Element == Int, S.Failure == Never, S.Iterator.Element == Int, S.Iterator.Failure == Never {
            left.union(right)
        }

        @Test
        func `the algebra of any set takes a persistent one`() {
            #expect(union(set(0..<6), set(3..<9)) == set(0..<9))
        }

        @Test
        func `forEach visits each member`() {
            var sum = 0
            set(0..<5).forEach { sum += $0 }
            #expect(sum == 10)
        }

        @Test
        func `the powerset joins by union and meets by intersection`() {
            let lattice = set(0..<9).powerset()
            #expect(lattice.top == set(0..<9))
            #expect(lattice.bottom == set(0..<0))
            #expect(lattice.join(set(0..<4), set(2..<6)) == set(0..<6))
            #expect(lattice.meet(set(0..<4), set(2..<6)) == set(2..<4))
        }

        @Test
        func `the powerset of near copies visits only what changed`() {
            let comparisons = Comparisons()
            var whole = Set<Member>.Persistent()
            for id in 0..<10_000 { whole.insert(Member(id, comparisons: comparisons)) }
            var part = whole
            part.remove(Member(5_000))
            let lattice = whole.powerset()
            comparisons.count = 0
            #expect(lattice.join(whole, part).count == 10_000)
            #expect(lattice.meet(whole, part).count == 9_999)
            #expect(comparisons.count < 400)
        }
    }
#endif
