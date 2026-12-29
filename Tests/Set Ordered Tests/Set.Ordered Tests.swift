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
import Set_Ordered
import Storage
import Tagged
import Testing

private typealias HeapStorage<E: ~Copyable> =
    Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>

private typealias OrderedColumn<E: Swift::Hashable & ~Copyable> =
    Hash.Indexed<Buffer<HeapStorage<E>>.Linear>

enum `Set.Ordered Tests` {}

extension `Set.Ordered Tests` {
    @Suite
    struct `Set.Ordered Column Law Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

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
        func `coherence holds through the ordered surface, direct column`() {
            var direct = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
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

        @Test
        func `coherence holds through the ordered surface, shared column`() {
            var shared = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            var i = 0
            while i < 16 {
                shared.insert(i &* 5)
                i += 1
            }
            _ = shared.remove(25)
            _ = shared.remove(0)
            let sharedViolations = shared.take().read { Hash.Coherence.violations($0) }
            #expect(sharedViolations.isEmpty, "\(sharedViolations)")
        }
    }
}

extension `Set.Ordered Tests` {
    @Suite(.serialized)
    struct `Set.Ordered Core Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `capacity holds the reserved room and grows with the members`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
            #expect(s.capacity >= Index<Int>.Count(4))
            var i = 0
            while i < 32 {
                s.insert(i)
                i += 1
            }
            let count = s.count
            #expect(s.capacity >= count)
        }

        @Test
        func `insert, contains, duplicate hand-back, remove, counts`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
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
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 2))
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
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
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

extension `Set.Ordered Tests` {
    @Suite(.serialized)
    struct `Set.Ordered Order Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `positional subscript reads insertion order, both columns`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
            s.insert(10)
            s.insert(20)
            s.insert(30)
            let a = s[0]
            let b = s[1]
            let c = s[2]
            #expect(a == 10)
            #expect(b == 20)
            #expect(c == 30)

            var t = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            t.insert(7)
            t.insert(8)
            let x = t[0]
            let y = t[1]
            #expect(x == 7)
            #expect(y == 8)
        }

        @Test
        func `index(of:) returns the insertion position; nil for absent members`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
            s.insert(10)
            s.insert(20)
            s.insert(30)
            let i10 = s.index(of: 10)
            let i30 = s.index(of: 30)
            let missing = s.index(of: 40)
            #expect(i10 == 0)
            #expect(i30 == 2)
            #expect(missing == nil)

            var t = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            t.insert(5)
            t.insert(6)
            let i6 = t.index(of: 6)
            let absent = t.index(of: 9)
            #expect(i6 == 1)
            #expect(absent == nil)
        }

        @Test
        func `removal shifts later members down; insertion order is preserved`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
            s.insert(1)
            s.insert(2)
            s.insert(3)
            s.insert(4)
            _ = s.remove(2)
            let a = s[0]
            let b = s[1]
            let c = s[2]
            #expect(a == 1)
            #expect(b == 3)
            #expect(c == 4)
            let i4 = s.index(of: 4)
            #expect(i4 == 2)
        }

        @Test
        func `re-insertion goes to the end`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
            s.insert(1)
            s.insert(2)
            s.insert(3)
            _ = s.remove(1)
            s.insert(1)
            var seen: [Int] = []
            s.forEach { seen.append($0) }
            #expect(seen == [2, 3, 1])
            let i1 = s.index(of: 1)
            #expect(i1 == 2)
        }

        @Test
        func `first and last track the insertion boundary; nil when empty`() {
            var s = Set<Int>.Ordered(minimumCapacity: .init(clamping: 4))
            let emptyFirst = s.first
            let emptyLast = s.last
            #expect(emptyFirst == nil)
            #expect(emptyLast == nil)
            s.insert(10)
            s.insert(20)
            s.insert(30)
            let f = s.first
            let l = s.last
            #expect(f == 10)
            #expect(l == 30)
            _ = s.remove(10)
            let f2 = s.first
            #expect(f2 == 20)
            _ = s.remove(30)
            let l2 = s.last
            #expect(l2 == 20)
        }
    }
}

extension `Set.Ordered Tests` {
    @Suite(.serialized)
    struct `Set.Ordered CoW Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `copies share until mutation; inserts detach through the box`() {
            var a = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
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
        func `ordered reads never detach; removal detaches; generic clone detaches`() {
            var a = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            a.insert(1)
            a.insert(2)
            let b = a
            let pos = a.index(of: 2)
            let head = a.first
            let tail = b.last
            let read = a[0]
            #expect(pos == 1)
            #expect(head == 1)
            #expect(tail == 2)
            #expect(read == 1)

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
            var a = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            a.insert(1)
            let b = a
            a.removeAll()
            let aEmpty = a.isEmpty
            let bHas = b.contains(1)
            #expect(aEmpty)
            #expect(bHas)
        }

        @Test
        func `equality and hashing are order-sensitive (the S5 carriers)`() {
            var a = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            a.insert(1)
            a.insert(2)
            var b = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            b.insert(1)
            b.insert(2)
            var c = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 4))
            c.insert(2)
            c.insert(1)
            #expect(a == b)
            #expect(a != c)
            let ha = a.hashValue
            let hb = b.hashValue
            #expect(ha == hb)
        }
    }
}

extension `Set.Ordered Tests` {
    @Suite
    struct `Set.Ordered Teardown Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `move-only members flow through and tear down exactly once`() {
            let probe = OrderedProbe()
            do {
                var s = Set<OrderedItem>.Ordered(minimumCapacity: .init(clamping: 4))
                s.insert(OrderedItem(1, probe))
                s.insert(OrderedItem(2, probe))
                let has = s.contains(OrderedItem(2, probe))
                #expect(has)
                if let removed: OrderedItem = s.remove(OrderedItem(1, probe)) {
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
        func `positional reads borrow move-only members in place`() {
            let probe = OrderedProbe()
            do {
                var s = Set<OrderedItem>.Ordered(minimumCapacity: .init(clamping: 4))
                s.insert(OrderedItem(7, probe))
                s.insert(OrderedItem(8, probe))
                let id0 = s[unchecked: 0].id
                let id1 = s[unchecked: 1].id
                #expect(id0 == 7)
                #expect(id1 == 8)
                let pos = s.index(of: OrderedItem(8, probe))
                #expect(pos == 1)
            }
            let sevens = probe.destroyed.sorted().filter { $0 == 7 }.count
            #expect(sevens == 1)
        }

        @Test
        func `the boxed move-only lane tears down via the box drain`() {
            let probe = OrderedProbe()
            do {
                var s = __Set<Buffer<OrderedColumn<OrderedItem>>.Shared>.Ordered(
                    minimumCapacity: .init(clamping: 4)
                )
                s.insert(OrderedItem(7, probe))
                s.insert(OrderedItem(8, probe))
                let n = s.count
                #expect(n == Index<OrderedItem>.Count(2))
            }
            let all = probe.destroyed.sorted()
            #expect(all == [7, 8])
        }
    }
}

private struct OrderedItem: ~Copyable {
    let id: Int
    private let probe: OrderedProbe

    init(_ id: Int, _ probe: OrderedProbe) {
        self.id = id
        self.probe = probe
    }

    deinit { probe.destroyed.append(id) }
}

extension OrderedItem: Swift::Hashable {
    borrowing func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: borrowing OrderedItem, rhs: borrowing OrderedItem) -> Bool {
        lhs.id == rhs.id
    }
}

private final class OrderedProbe {
    var destroyed: [Int] = []
}

extension `Set.Ordered Tests` {
    @Suite
    struct `Set.Ordered Sendable Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `sendable composes through both columns`() {
            let a = Set<Int>.Ordered(minimumCapacity: .init(clamping: 1))
            requireSendable(a)
            let b = __Set<Buffer<OrderedColumn<Int>>.Shared>.Ordered(minimumCapacity: .init(clamping: 1))
            requireSendable(b)
            #expect(Bool(true))
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
