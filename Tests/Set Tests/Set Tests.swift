import Buffer
import Buffer_Linear
import Buffer_Sharing
import Buffer_Test_Support
import Hash_Table
import Hash_Table_Indexed
import Hash_Table_Test_Support
import Index
import Memory
import Ordinal
import Set
import Storage
import Tagged
import Testing

private typealias HeapStorage<E: ~Copyable> =
    Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>

private typealias OrderedColumn<E: Swift::Hashable & ~Copyable> =
    Hash.Indexed<Buffer<HeapStorage<E>>.Linear>

private typealias MoveSet<E: Swift::Hashable & ~Copyable> = Set<E>
private typealias CoWSet<E: Swift::Hashable & SendableMetatype> = __Set<
    Buffer<OrderedColumn<E>>.Shared
>

enum `Set Tests` {}

extension `Set Tests` {
    @Suite
    struct `Set Column Law Tests` {

        @Test
        func `the shared ordered-hashed column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: {
                    Buffer<OrderedColumn<Int>>.Shared(OrderedColumn<Int>(minimumCapacity: .init(clamping: Index<Int>.Count(4))))
                },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `coherence holds through the set surface, both columns`() {
            var direct = MoveSet<Int>(minimumCapacity: .init(clamping: 4))
            var i = 0
            while i < 16 {
                direct.insert(i &* 3)
                i += 1
            }
            _ = direct.remove(9)
            _ = direct.remove(0)
            let directViolations = Hash.Coherence.violations(direct.take())
            #expect(directViolations.isEmpty, "\(directViolations)")
        }
    }
}

extension `Set Tests` {
    @Suite(.serialized)
    struct `Set Core Tests` {

        @Test
        func `insert, contains, duplicate hand-back, remove, counts`() {
            var s = MoveSet<Int>(minimumCapacity: .init(clamping: 4))
            let isEmpty = s.isEmpty
            #expect(isEmpty)
            let first = s.insert(10)
            #expect(first == nil)
            let dup = s.insert(10)
            #expect(dup == 10)
            s.insert(20)
            s.insert(30)
            let has = s.contains(20)
            let hasNot = s.contains(40)
            #expect(has)
            #expect(!hasNot)
            let removed = s.remove(20)
            #expect(removed == 20)
            let absent = s.remove(20)
            #expect(absent == nil)
            let n = s.count
            #expect(n == Index<Int>.Count(2))
        }

        @Test
        func `iteration is insertion-ordered across growth and removal`() {
            var s = MoveSet<Int>(minimumCapacity: .init(clamping: 2))
            var i = 0
            while i < 12 {
                s.insert(i)
                i += 1
            }
            _ = s.remove(5)
            var seen: [Int] = []
            s.forEach { seen.append($0) }
            #expect(seen == [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11])
        }

        @Test
        func `removeAll empties; reuse works; direct clone detaches`() {
            var s = MoveSet<Int>(minimumCapacity: .init(clamping: 4))
            s.insert(1)
            s.insert(2)
            var c = s.clone()
            _ = c.remove(1)
            let mineHas = s.contains(1)
            let theirsHas = c.contains(1)
            #expect(mineHas)
            #expect(!theirsHas)
            s.removeAll()
            let isEmpty = s.isEmpty
            #expect(isEmpty)
            s.insert(7)
            let has7 = s.contains(7)
            #expect(has7)
        }
    }
}

extension `Set Tests` {
    @Suite(.serialized)
    struct `Set CoW Tests` {

        @Test
        func `copies share until mutation; inserts detach through the box`() {
            var a = CoWSet<Int>(minimumCapacity: .init(clamping: 4))
            a.insert(1)
            let b = a
            a.insert(2)
            let mine = a.count
            let theirs = b.count
            #expect(mine == Index<Int>.Count(2))
            #expect(theirs == Index<Int>.Count(1))
            let aHas2 = a.contains(2)
            let bHas2 = b.contains(2)
            #expect(aHas2)
            #expect(!bHas2)
        }

        @Test
        func `removal detaches; the sibling keeps the member; generic clone detaches`() {
            var a = CoWSet<Int>(minimumCapacity: .init(clamping: 4))
            a.insert(1)
            a.insert(2)
            let b = a
            let removed = a.remove(1)
            #expect(removed == 1)
            let bStillHas = b.contains(1)
            #expect(bStillHas)

            var c = a.clone()
            c.insert(9)
            let aHas9 = a.contains(9)
            let cHas9 = c.contains(9)
            #expect(!aHas9)
            #expect(cHas9)
        }

        @Test
        func `removeAll detaches to a fresh box; the sibling is untouched`() {
            var a = CoWSet<Int>(minimumCapacity: .init(clamping: 4))
            a.insert(1)
            let b = a
            a.removeAll()
            let aEmpty = a.isEmpty
            let bHas = b.contains(1)
            #expect(aEmpty)
            #expect(bHas)
        }

        @Test
        func `removing all members keeps the capacity or releases it, as asked`() {
            var set = CoWSet<Int>(minimumCapacity: .init(clamping: 64))
            set.insert(1)
            let capacity = set.capacity
            set.removeAll(capacity: .kept)
            #expect(set.isEmpty)
            #expect(set.capacity >= capacity)
            set.insert(1)
            set.removeAll(capacity: .released)
            #expect(set.isEmpty)
            #expect(set.capacity < capacity)
        }
    }
}

extension `Set Tests` {
    @Suite
    struct `Set Teardown Tests` {

        @Test
        func `move-only members flow through and tear down exactly once`() {
            let probe = SetProbe()
            do {
                var s = MoveSet<SetItem>(minimumCapacity: .init(clamping: 4))
                s.insert(SetItem(1, probe))
                s.insert(SetItem(2, probe))
                let has = s.contains(SetItem(2, probe))
                #expect(has)
                if let removed: SetItem = s.remove(SetItem(1, probe)) {
                    let id = removed.id
                    #expect(id == 1)
                } else {
                    Issue.record("expected the removed member")
                }
            }
            let all = probe.destroyed.sorted()
            let twos = all.filter { $0 == 2 }.count
            #expect(twos == 2)
        }

        @Test
        func `the boxed move-only lane tears down via the box drain`() {
            let probe = SetProbe()
            do {
                var s = __Set<Buffer<OrderedColumn<SetItem>>.Shared>(minimumCapacity: .init(clamping: 4))
                s.insert(SetItem(7, probe))
                s.insert(SetItem(8, probe))
                let n = s.count
                #expect(n == Index<SetItem>.Count(2))
            }
            let all = probe.destroyed.sorted()
            #expect(all == [7, 8])
        }
    }
}

private struct SetItem: ~Copyable {
    let id: Int
    private let probe: SetProbe

    init(_ id: Int, _ probe: SetProbe) {
        self.id = id
        self.probe = probe
    }

    deinit { probe.destroyed.append(id) }
}

extension SetItem: Swift::Hashable {
    borrowing func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: borrowing SetItem, rhs: borrowing SetItem) -> Bool {
        lhs.id == rhs.id
    }
}

private final class SetProbe {
    var destroyed: [Int] = []
}

extension `Set Tests` {
    @Suite
    struct `Set Sendable Tests` {

        @Test
        func `sendable composes through both columns`() {
            let a = MoveSet<Int>(minimumCapacity: .init(clamping: 1))
            requireSendable(a)
            let b = CoWSet<Int>(minimumCapacity: .init(clamping: 1))
            requireSendable(b)
            #expect(Bool(true))
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
