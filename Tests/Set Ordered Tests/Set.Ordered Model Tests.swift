import Buffer
import Buffer_Linear
import Buffer_Sharing
public import Buffer_Test_Support
import Cardinal
import Hash_Table_Test_Support
import Index
import Memory
import Ordinal
import Set
import Set_Ordered
import Storage
import Tagged
import Testing

private typealias HeapStorage<E: ~Copyable> =
    Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>

private typealias OrderedColumn<E: Swift::Hashable & ~Copyable> =
    Hash.Indexed<Buffer<HeapStorage<E>>.Linear>

private struct TrackedMember: ~Copyable {
    let tracked: Model.Element.Tracked

    init(id: Ordinal, group: Ordinal, census: Model.Census) {
        tracked = Model.Element.Tracked(id: id, group: group, census: census)
    }
}

extension TrackedMember: Swift::Hashable {

    var id: Ordinal { tracked.id }

    var group: Ordinal { tracked.group }

    borrowing func hash(into hasher: inout Hasher) {
        hasher.combine(tracked.group)
    }

    static func == (lhs: borrowing TrackedMember, rhs: borrowing TrackedMember) -> Bool {
        lhs.id == rhs.id
    }
}

extension Model.Random {
    fileprivate mutating func position(below count: Int) -> Int {
        Int(bitPattern: below(Cardinal(UInt(count))))
    }
}

private final class Member {
    let id: Ordinal
    let group: Ordinal
    let serial: Ordinal
    private let census: Model.Census

    init(id: Ordinal, group: Ordinal, census: Model.Census) {
        self.id = id
        self.group = group
        self.census = census
        self.serial = census.mint()
    }

    deinit {
        census.record(death: serial)
    }
}

extension Member: Swift::Hashable {
    borrowing func hash(into hasher: inout Hasher) {
        hasher.combine(group)
    }

    static func == (lhs: borrowing Member, rhs: borrowing Member) -> Bool {
        lhs.id == rhs.id
    }
}

private struct Reference {
    var members: [(id: Ordinal, group: Ordinal)] = []
    var ids: Swift::Set<Ordinal> = []
    var graveyard: [(id: Ordinal, group: Ordinal)] = []
}

extension Reference {
    mutating func append(id: Ordinal, group: Ordinal) {
        members.append((id, group))
        ids.insert(id)
    }

    mutating func remove(at index: Int) {
        let member = members.remove(at: index)
        ids.remove(member.id)
        retire(member)
    }

    mutating func removeAll() {
        for member in members.prefix(4) { retire(member) }
        members.removeAll()
        ids.removeAll()
    }

    private mutating func retire(_ member: (id: Ordinal, group: Ordinal)) {
        graveyard.append(member)
        if graveyard.count > 8 {
            graveyard.removeFirst(graveyard.count - 8)
        }
    }
}

private struct DirectStream: ~Copyable {
    var set: Set<TrackedMember>.Ordered
    var model = Reference()
    var rng: Model.Random
    var verdict: Model.Verdict
    var nextID = 0
    let collisionDivisor = 4
    let census: Model.Census

    init(seed: UInt64, census: Model.Census) {
        var rng = Model.Random(seed: seed)
        self.set = Set<TrackedMember>.Ordered(
            minimumCapacity: .init(clamping: Index<TrackedMember>.Count(Cardinal(rng.below(17))))
        )
        self.rng = rng
        self.verdict = Model.Verdict(seed: seed)
        self.census = census
    }
}

extension DirectStream {
    mutating func freshID() -> (id: Ordinal, group: Ordinal) {
        let minted = (Ordinal(UInt(nextID)), Ordinal(UInt(nextID / collisionDivisor)))
        nextID += 1
        return minted
    }

    func probe(_ member: (id: Ordinal, group: Ordinal)) -> TrackedMember {
        TrackedMember(id: member.id, group: member.group, census: census)
    }

    mutating func insertFresh() {
        let minted = freshID()
        verdict.record("insert id=\(minted.id) g=\(minted.group)")
        if let rejected = set.insert(probe(minted)) {
            verdict.diverged(["insert of fresh id \(rejected.id) was rejected as a duplicate"])
        } else {
            model.append(id: minted.id, group: minted.group)
        }
    }

    mutating func insertDuplicate() {
        let pick = model.members[rng.position(below: model.members.count)]
        verdict.record("dup id=\(pick.id)")
        if let rejected = set.insert(probe(pick)) {
            if rejected.id != pick.id {
                verdict.diverged(["duplicate hand-back id \(rejected.id), expected \(pick.id)"])
            }
        } else {
            verdict.diverged(["duplicate id \(pick.id) was inserted as fresh"])
        }
    }

    mutating func removePresent() {
        let index = rng.position(below: model.members.count)
        let pick = model.members[index]
        verdict.record("remove id=\(pick.id) @\(index)")
        if let removed = set.remove(probe(pick)) {
            if removed.id != pick.id {
                verdict.diverged(["remove(id \(pick.id)) returned id \(removed.id)"])
            }
            model.remove(at: index)
        } else {
            verdict.diverged(["remove(id \(pick.id)) found nothing for a live member"])
        }
    }

    mutating func removeAbsent() {
        let minted = freshID()
        verdict.record("absent id=\(minted.id)")
        if let removed = set.remove(probe(minted)) {
            verdict.diverged(["remove of never-inserted id \(minted.id) returned id \(removed.id)"])
        }
    }

    mutating func containsHit() {
        let pick = model.members[rng.position(below: model.members.count)]
        verdict.record("has id=\(pick.id)")
        if !set.contains(probe(pick)) {
            verdict.diverged(["live id \(pick.id) is not contained"])
        }
    }

    mutating func indexHit() {
        let index = rng.position(below: model.members.count)
        let pick = model.members[index]
        verdict.record("idx id=\(pick.id) @\(index)")
        let position = set.index(of: probe(pick))
        if position != Index<TrackedMember>(Ordinal(UInt(index))) {
            verdict.diverged([
                "index(of: id \(pick.id)): \(String(describing: position)), model \(index)"
            ])
        }
    }

    mutating func indexMiss() {
        let minted = freshID()
        verdict.record("idx-miss id=\(minted.id)")
        let position = set.index(of: probe(minted))
        if position != nil {
            verdict.diverged([
                "index(of:) resolved a never-inserted id \(minted.id): \(String(describing: position))"
            ])
        }
    }

    mutating func walkOrder() {
        verdict.record("walk \(model.members.count)")
        var seen: [Ordinal] = []
        set.forEach { (member: borrowing TrackedMember) in seen.append(member.id) }
        let expected = model.members.map { $0.id }
        if seen != expected {
            verdict.diverged(["forEach walked \(seen), model insertion order \(expected)"])
        }
    }

    mutating func wipe() {
        let keep = rng.chance(50)
        verdict.record("wipe keep=\(keep)")
        set.removeAll(capacity: keep ? .kept : .released)
        model.removeAll()
    }

    func audit() -> [String] {
        var findings: [String] = []
        if set.count != Index<TrackedMember>.Count(UInt(model.members.count)) {
            findings.append("count: set \(set.count), model \(model.members.count)")
        }
        var seen: [Ordinal] = []
        set.forEach { (member: borrowing TrackedMember) in seen.append(member.id) }
        let expected = model.members.map { $0.id }
        if seen != expected {
            findings.append("order: set \(seen), model \(expected)")
        }
        for (offset, member) in model.members.enumerated() {
            let position = set.index(of: probe(member))
            if position != Index<TrackedMember>(Ordinal(UInt(offset))) {
                findings.append(
                    "index(of: id \(member.id)): \(String(describing: position)), model \(offset)"
                )
            }
        }
        for retired in model.graveyard where !model.ids.contains(retired.id) {
            if set.contains(probe(retired)) {
                findings.append("retired id \(retired.id) is still reachable")
            }
        }
        return findings
    }

    mutating func step() {
        var branch = rng.below(100)
        if model.members.isEmpty, branch >= 30, branch < 92 { branch = 0 }

        switch branch {
        case 0..<30: insertFresh()
        case 30..<38: insertDuplicate()
        case 38..<58: removePresent()
        case 58..<62: removeAbsent()
        case 62..<72: containsHit()
        case 72..<82: indexHit()
        case 82..<86: indexMiss()
        case 86..<92: walkOrder()
        default: wipe()
        }
    }

    mutating func run() {
        let operations = Model.operations(default: 800)
        var op: Ordinal = .zero
        while op < operations, verdict.isClean {
            step()
            if Model.shouldAudit(op: op, of: operations) {
                verdict.diverged(audit())
            }
            op = op.successor.saturating()
        }
    }

    consuming func finish() -> Model.Verdict {
        verdict
    }
}

private func runDirectStream(seed: UInt64) -> Model.Verdict {
    let census = Model.Census()
    var stream = DirectStream(seed: seed, census: census)
    stream.run()
    var verdict = stream.finish()

    if !census.isExact {
        verdict.findings.append(
            "teardown multiset broken: \(census.born.count) born vs \(census.died.count) died"
        )
    }
    return verdict
}

private struct FleetStream {
    var siblings: [__Set<Buffer<OrderedColumn<Member>>.Shared>.Ordered]
    var models: [Reference]
    var rng: Model.Random
    var verdict: Model.Verdict
    var nextID = 0
    let collisionDivisor = 4
    let census: Model.Census

    init(seed: UInt64, census: Model.Census) {
        var rng = Model.Random(seed: seed)
        self.siblings = [
            __Set<Buffer<OrderedColumn<Member>>.Shared>.Ordered(
                minimumCapacity: .init(clamping: Index<Member>.Count(Cardinal(rng.below(9))))
            )
        ]
        self.models = [Reference()]
        self.rng = rng
        self.verdict = Model.Verdict(seed: seed)
        self.census = census
    }
}

extension FleetStream {
    mutating func freshID() -> (id: Ordinal, group: Ordinal) {
        let minted = (Ordinal(UInt(nextID)), Ordinal(UInt(nextID / collisionDivisor)))
        nextID += 1
        return minted
    }

    func probe(_ member: (id: Ordinal, group: Ordinal)) -> Member {
        Member(id: member.id, group: member.group, census: census)
    }

    mutating func fork() {
        let source = rng.position(below: siblings.count)
        verdict.record("fork ←\(source) (\(siblings.count + 1) siblings)")
        siblings.append(siblings[source])
        models.append(models[source])
    }

    mutating func drop() {
        let target = rng.position(below: siblings.count)
        verdict.record("drop \(target)")
        siblings.remove(at: target)
        models.remove(at: target)
    }

    mutating func insertFresh(into target: Int) {
        let minted = freshID()
        verdict.record("insert[\(target)] id=\(minted.id) g=\(minted.group)")
        if let rejected = siblings[target].insert(probe(minted)) {
            verdict.diverged(["insert of fresh id \(rejected.id) was rejected as a duplicate"])
        } else {
            models[target].append(id: minted.id, group: minted.group)
        }
    }

    mutating func removePresent(from target: Int) {
        let index = rng.position(below: models[target].members.count)
        let pick = models[target].members[index]
        verdict.record("remove[\(target)] id=\(pick.id) @\(index)")
        if let removed = siblings[target].remove(probe(pick)) {
            if removed.id != pick.id {
                verdict.diverged(["remove(id \(pick.id)) returned id \(removed.id)"])
            }
            models[target].remove(at: index)
        } else {
            verdict.diverged(["remove(id \(pick.id)) found nothing on sibling \(target)"])
        }
    }

    mutating func indexHit(on target: Int) {
        let index = rng.position(below: models[target].members.count)
        let pick = models[target].members[index]
        verdict.record("idx[\(target)] id=\(pick.id) @\(index)")
        let position = siblings[target].index(of: probe(pick))
        if position != Index<Member>(Ordinal(UInt(index))) {
            verdict.diverged([
                "index(of: id \(pick.id)) on sibling \(target): \(String(describing: position)), model \(index)"
            ])
        }
    }

    mutating func containsHit(on target: Int) {
        let pick = models[target].members[rng.position(below: models[target].members.count)]
        verdict.record("has[\(target)] id=\(pick.id)")
        if !siblings[target].contains(probe(pick)) {
            verdict.diverged(["live id \(pick.id) is not contained on sibling \(target)"])
        }
    }

    mutating func walkOrder(on target: Int) {
        verdict.record("walk[\(target)] \(models[target].members.count)")
        var seen: [Ordinal] = []
        siblings[target].forEach { (member: borrowing Member) in seen.append(member.id) }
        let expected = models[target].members.map { $0.id }
        if seen != expected {
            verdict.diverged(["forEach on sibling \(target) walked \(seen), model \(expected)"])
        }
    }

    mutating func wipe(_ target: Int) {
        let keep = rng.chance(50)
        verdict.record("wipe[\(target)] keep=\(keep)")
        siblings[target].removeAll(capacity: keep ? .kept : .released)
        models[target].removeAll()
    }

    func audit() -> [String] {
        var findings: [String] = []
        for (index, model) in models.enumerated() {
            if siblings[index].count != Index<Member>.Count(UInt(model.members.count)) {
                findings.append(
                    "sibling \(index) count \(siblings[index].count), model \(model.members.count)"
                )
            }
            var seen: [Ordinal] = []
            siblings[index].forEach { (member: borrowing Member) in seen.append(member.id) }
            let expected = model.members.map { $0.id }
            if seen != expected {
                findings.append("sibling \(index) order \(seen), model \(expected)")
            }
            for (offset, member) in model.members.enumerated() {
                let position = siblings[index].index(of: probe(member))
                if position != Index<Member>(Ordinal(UInt(offset))) {
                    findings.append(
                        "sibling \(index) index(of: id \(member.id)): \(String(describing: position)), model \(offset)"
                    )
                }
            }
        }
        return findings
    }

    mutating func step() {
        let target = rng.position(below: siblings.count)
        var branch = rng.below(100)
        if models[target].members.isEmpty, branch >= 16, branch < 92 { branch = 10 }

        switch branch {
        case 0..<10 where siblings.count < 4: fork()
        case 0..<10: insertFresh(into: target)
        case 10..<16: insertFresh(into: target)
        case 16..<26 where siblings.count > 1: drop()
        case 16..<26: insertFresh(into: target)
        case 26..<46: removePresent(from: target)
        case 46..<60: indexHit(on: target)
        case 60..<74: containsHit(on: target)
        case 74..<92: walkOrder(on: target)
        default: wipe(target)
        }
    }

    mutating func run() {
        let operations = Model.operations(default: 800)
        var op: Ordinal = .zero
        while op < operations, verdict.isClean {
            step()
            if Model.shouldAudit(op: op, of: operations) {
                verdict.diverged(audit())
            }
            op = op.successor.saturating()
        }
    }
}

private func runFleetStream(seed: UInt64) -> Model.Verdict {
    let census = Model.Census()
    var verdict: Model.Verdict
    do {
        var stream = FleetStream(seed: seed, census: census)
        stream.run()
        verdict = stream.verdict
    }

    if !census.isExact {
        verdict.findings.append(
            "teardown multiset broken across the fleet: \(census.born.count) born vs \(census.died.count) died"
        )
    }
    return verdict
}

enum `Set.Ordered Model Tests` {}

extension `Set.Ordered Model Tests` {
    @Suite
    struct `Set.Ordered Model` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Set.Ordered Model Tests`.`Set.Ordered Model`.Integration {
    @Test(arguments: Model.seeds(default: [0x02DE_2ED1, 0x02DE_2ED2]))
    func `direct move-only stream: order, positions, and exact teardown`(seed: UInt64) {
        let verdict = runDirectStream(seed: seed)
        #expect(verdict.isClean, Comment(rawValue: verdict.report))
    }

    @Test(arguments: Model.seeds(default: [0x02DE_F1E1, 0x02DE_F1E2, 0x02DE_F1E3]))
    func `shared sibling fleet: order and positions hold per fork; refcounts end exact`(
        seed: UInt64
    ) {
        let verdict = runFleetStream(seed: seed)
        #expect(verdict.isClean, Comment(rawValue: verdict.report))
    }
}

extension `Set.Ordered Model Tests`.`Set.Ordered Model`.Unit {
    @Test
    func `index(of:) tracks the backward-shift: positions compact after removal`() {
        let census = Model.Census()
        var set = Set<TrackedMember>.Ordered(
            minimumCapacity: .init(clamping: Index<TrackedMember>.Count(8))
        )
        for id in 0..<6 {
            set.insert(TrackedMember(id: Ordinal(UInt(id)), group: Ordinal(UInt(id / 2)), census: census))
        }
        _ = set.remove(TrackedMember(id: 2, group: 1, census: census))

        let expectations: [(id: Ordinal, group: Ordinal, position: UInt)] = [
            (0, 0, 0), (1, 0, 1), (3, 1, 2), (4, 2, 3), (5, 2, 4),
        ]
        for entry in expectations {
            let position = set.index(
                of: TrackedMember(id: entry.id, group: entry.group, census: census)
            )
            #expect(position == Index<TrackedMember>(Ordinal(entry.position)))
        }
        let gone = set.index(of: TrackedMember(id: 2, group: 1, census: census))
        #expect(gone == nil)
    }
}

extension `Set.Ordered Model Tests`.`Set.Ordered Model`.`Edge Case` {
    @Test
    func `a sibling's removal does not move the other sibling's positions`() {
        let census = Model.Census()
        var first = __Set<Buffer<OrderedColumn<Member>>.Shared>.Ordered(
            minimumCapacity: .init(clamping: Index<Member>.Count(4))
        )
        first.insert(Member(id: 1, group: 0, census: census))
        first.insert(Member(id: 2, group: 0, census: census))
        first.insert(Member(id: 3, group: 0, census: census))
        var second = first

        _ = second.remove(Member(id: 1, group: 0, census: census))

        let secondTwo = second.index(of: Member(id: 2, group: 0, census: census))
        #expect(secondTwo == 0)
        let firstTwo = first.index(of: Member(id: 2, group: 0, census: census))
        #expect(firstTwo == 1)
        let firstOne = first.index(of: Member(id: 1, group: 0, census: census))
        #expect(firstOne == 0)
    }
}
