#if Persistent
    import Buffer_Test_Support
    import Cardinal
    import Ordinal
    import Set_Persistent
    import Testing

    @Suite
    struct `__SetPersistent Tests` {

        @Test
        func `insert hands back a member that is already held and keeps the first`() {
            let first = Comparisons()
            var set = Set<Member>.Persistent()
            #expect(set.insert(Member(1, comparisons: first)) == nil)
            #expect(set.insert(Member(1))?.comparisons == nil)
            #expect(set.count == 1)
            #expect(set.remove(Member(1))?.comparisons === first)
            #expect(set.remove(Member(1)) == nil)
            #expect(set.isEmpty)
        }

        @Test
        func `the trie of a set makes that set again`() {
            var set = Set<Int>.Persistent()
            for id in 0..<10 { set.insert(id) }
            #expect(Set<Int>.Persistent(trie: set.trie) == set)
        }

        @Test
        func `removeAll empties one copy`() {
            var set = Set<Int>.Persistent()
            for id in 0..<10 { set.insert(id) }
            let copy = set
            set.removeAll()
            #expect(set.isEmpty)
            #expect(set == .init())
            #expect(copy.count == 10)
        }

        @Test
        func `iteration gives each member once`() {
            var set = Set<Int>.Persistent()
            for id in 0..<100 { set.insert(id) }
            var seen: [Int] = []
            for id in set { seen.append(id) }
            #expect(seen.sorted() == Array(0..<100))
            #expect(set.underestimatedCount == 100)
        }

        @Test
        func `sets built in different orders are equal and hash equally`() {
            var up = Set<Int>.Persistent()
            var down = Set<Int>.Persistent()
            for id in 0..<100 { up.insert(id) }
            for id in (0..<100).reversed() { down.insert(id) }
            #expect(up == down)
            #expect(up.hashValue == down.hashValue)
            down.remove(50)
            #expect(up != down)
        }

        @Test
        func `the algebra of two near copies visits only what changed`() {
            let comparisons = Comparisons()
            var set = Set<Member>.Persistent()
            for id in 0..<10_000 { set.insert(Member(id, comparisons: comparisons)) }
            var copy = set
            copy.insert(Member(10_000, comparisons: comparisons))
            copy.remove(Member(5_000))
            func visited<Result>(_ body: () -> Result) -> (result: Result, comparisons: Int) {
                comparisons.count = 0
                return (body(), comparisons.count)
            }
            let difference = visited { set.symmetric(difference: copy) }
            #expect(difference.result.map(\.id).sorted() == [5_000, 10_000])
            let counts = [
                difference.comparisons,
                visited { set.union(copy) }.comparisons,
                visited { set.intersection(copy) }.comparisons,
                visited { set.subtracting(copy) }.comparisons,
                visited { set.isDisjoint(with: copy) }.comparisons,
                visited { set.isSubset(of: copy) }.comparisons,
                visited { copy.isSuperset(of: set) }.comparisons,
                visited { set.isEqual(to: copy) }.comparisons,
            ]
            #expect(counts.allSatisfy { $0 < 200 }, "\(counts)")
        }

        @Test(arguments: Model.seeds(default: [0x5E7_0001, 0x5E7_0002, 0x5E7_0003]))
        func `every copy holds its own members after each step on another`(seed: UInt64) {
            var random = Model.Random(seed: seed)
            var siblings = [Pair()]
            for _ in 0..<600 {
                if siblings.count < 5, random.chance(5) { siblings.append(siblings[0]) }
                let target = Int(bitPattern: random.below(Cardinal(UInt(siblings.count))))
                let agrees = siblings[target].step(&random)
                #expect(agrees)
                #expect(siblings.allSatisfy { $0.holds })
            }
        }

        @Test(arguments: Model.seeds(default: [0x5E7_0011, 0x5E7_0012, 0x5E7_0013, 0x5E7_0014]))
        func `the algebra agrees with the standard library's set`(seed: UInt64) {
            var random = Model.Random(seed: seed)
            for steps in 0..<40 {
                let left = Pair(steps: steps * 3, &random)
                var right = random.chance(50) ? left : Pair(steps: 40, &random)
                for _ in 0..<steps % 5 { _ = right.step(&random) }
                #expect(Pair(set: left.set.union(right.set), model: left.model.union(right.model)).holds)
                #expect(
                    Pair(set: left.set.intersection(right.set), model: left.model.intersection(right.model)).holds
                )
                #expect(Pair(set: left.set.subtracting(right.set), model: left.model.subtracting(right.model)).holds)
                #expect(
                    Pair(
                        set: left.set.symmetric(difference: right.set),
                        model: left.model.symmetricDifference(right.model)
                    ).holds
                )
                let common = Pair(
                    set: left.set.intersection(right.set),
                    model: left.model.intersection(right.model)
                )
                for (first, second) in [(left, right), (common, left), (left, common), (left, left)] {
                    #expect(first.set.isDisjoint(with: second.set) == first.model.isDisjoint(with: second.model))
                    #expect(first.set.isSubset(of: second.set) == first.model.isSubset(of: second.model))
                    #expect(first.set.isSuperset(of: second.set) == first.model.isSuperset(of: second.model))
                    #expect(first.set.isStrictSubset(of: second.set) == first.model.isStrictSubset(of: second.model))
                    #expect(
                        first.set.isStrictSuperset(of: second.set) == first.model.isStrictSuperset(of: second.model)
                    )
                    #expect(first.set.isEqual(to: second.set) == (first.model == second.model))
                }
            }
        }
    }
#endif
