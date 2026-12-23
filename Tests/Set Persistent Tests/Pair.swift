#if Persistent
    import Buffer_Test_Support
    import Cardinal
    import Ordinal
    import Set_Persistent

    struct Pair {
        var set = __SetPersistent<Member>()
        var model: Swift::Set<Int> = []
    }

    extension Pair {

        init(steps: Int, _ random: inout Model.Random) {
            for _ in 0..<steps { _ = step(&random) }
        }

        var holds: Bool {
            Int(bitPattern: set.count) == model.count
                && set.isEmpty == model.isEmpty
                && set.map(\.id).sorted() == model.sorted()
                && (0..<64).allSatisfy { set.contains(Member($0, per: 4)) == model.contains($0) }
        }

        mutating func step(_ random: inout Model.Random) -> Bool {
            let id = Int(bitPattern: random.below(64))
            let member = Member(id, per: 4)
            return random.chance(60)
                ? (set.insert(member) == nil) == model.insert(id).inserted
                : set.remove(member)?.id == model.remove(id)
        }
    }
#endif
