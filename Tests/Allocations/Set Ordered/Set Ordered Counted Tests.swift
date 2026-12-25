#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Buffer_Sharing
    import Cardinal
    import Hash_Table
    import Hash_Table_Indexed
    import Index
    import Memory
    import Set
    import Set_Ordered
    import Storage
    import Tagged
    import Testing

    typealias __CountedOrderedSet<E: Swift.Hashable & ~Swift.Copyable> =
        __SetOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>

    typealias __CountedSharedOrderedSet<E: Swift.Hashable & ~Swift.Copyable> =
        __SetOrdered<Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared>

    struct __CountedOrderedToken: ~Swift.Copyable, Swift.Hashable {
        let value: Swift.Int

        static func == (lhs: borrowing Self, rhs: borrowing Self) -> Swift.Bool { lhs.value == rhs.value }

        func hash(into hasher: inout Swift.Hasher) { hasher.combine(value) }
    }

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let orderedCapacity = Tagged<Swift.Int, Cardinal>(16 as Swift.UInt)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let orderedElement: Swift.Int = 2
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let orderedIndex: Index<Swift.Int> = 1

        static func plainOrdered() -> __CountedOrderedSet<Swift.Int> {
            var set = __CountedOrderedSet<Swift.Int>(minimumCapacity: Self.orderedCapacity)
            for element in 1...3 { set.insert(element) }
            return set
        }

        static func sharedOrdered() -> __CountedSharedOrderedSet<Swift.Int> {
            var set = __CountedSharedOrderedSet<Swift.Int>(minimumCapacity: Self.orderedCapacity)
            for element in 1...3 { set.insert(element) }
            return set
        }

        @Test
        func `__SetOrdered.init(minimumCapacity:) by hand`() {
            Self.record(
                "__SetOrdered.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 4
            ) {
                Benchmark.consume(__CountedOrderedSet<Swift.Int>(minimumCapacity: Self.orderedCapacity))
            }
        }

        @Test
        func `__SetOrdered.init(minimumCapacity:) shared by hand`() {
            Self.record(
                "__SetOrdered.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable & SendableMetatype, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 6
            ) {
                Benchmark.consume(__CountedSharedOrderedSet<Swift.Int>(minimumCapacity: Self.orderedCapacity))
            }
        }

        @Test
        func `__SetOrdered.init(minimumCapacity:) shared noncopyable by hand`() {
            Self.record(
                "__SetOrdered.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable & SendableMetatype, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 3
            ) {
                let set = __CountedSharedOrderedSet<__CountedOrderedToken>(minimumCapacity: .zero)
                Benchmark.consume(set.isEmpty)
            }
        }

        @Test
        func `an empty Set.Ordered allocates nothing`() {
            Self.record(
                "__SetOrdered.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 0
            ) {
                Benchmark.consume(__CountedOrderedSet<Swift.String>())
            }
        }

        @Test
        func `an empty shared Set.Ordered allocates only the box its copies share`() {
            Self.record(
                "__SetOrdered.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable & SendableMetatype, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 1
            ) {
                Benchmark.consume(__CountedSharedOrderedSet<Swift.String>())
            }
        }

        @Test
        func `__SetOrdered.count by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.count", expected: 0) { Benchmark.consume(set.count) }
        }

        @Test
        func `__SetOrdered.isEmpty by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.isEmpty", expected: 0) { Benchmark.consume(set.isEmpty) }
        }

        @Test
        func `__SetOrdered.capacity by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.capacity", expected: 0) { Benchmark.consume(set.capacity) }
        }

        @Test
        func `__SetOrdered.subscript(_:) by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.subscript(_:)", expected: 0) { Benchmark.consume(set[Self.orderedIndex]) }
        }

        @Test
        func `__SetOrdered.first by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.first", expected: 0) { Benchmark.consume(set.first) }
        }

        @Test
        func `__SetOrdered.last by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.last", expected: 0) { Benchmark.consume(set.last) }
        }

        @Test
        func `__SetOrdered.insert(_:) by hand`() {
            var set = __CountedOrderedSet<Swift.Int>(minimumCapacity: Self.orderedCapacity)
            var element = 0
            Self.record("__SetOrdered.insert(_:)", expected: 0) {
                element += 1
                Benchmark.consume(set.insert(element))
            }
        }

        @Test
        func `__SetOrdered.insert(_:) shared by hand`() {
            var set = __CountedSharedOrderedSet<Swift.Int>(minimumCapacity: Self.orderedCapacity)
            var element = 0
            Self.record("__SetOrdered.insert(_:)", expected: 0) {
                element += 1
                Benchmark.consume(set.insert(element))
            }
        }

        @Test
        func `__SetOrdered.insert(_:at:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.insert(_:at:)", expected: 0) {
                Benchmark.consume(set.insert(9, at: Self.orderedIndex))
                Benchmark.consume(set.remove(9))
            }
        }

        @Test
        func `__SetOrdered.insert(_:at:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.insert(_:at:)", expected: 0) {
                Benchmark.consume(set.insert(9, at: Self.orderedIndex))
                Benchmark.consume(set.remove(9))
            }
        }

        @Test
        func `__SetOrdered.remove(at:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.remove(at:)", expected: 0) {
                Benchmark.consume(set.insert(9))
                Benchmark.consume(set.remove(at: Self.orderedIndex))
                Benchmark.consume(set.insert(2))
                Benchmark.consume(set.remove(9))
            }
        }

        @Test
        func `__SetOrdered.remove(at:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.remove(at:)", expected: 0) {
                Benchmark.consume(set.insert(9))
                Benchmark.consume(set.remove(at: Self.orderedIndex))
                Benchmark.consume(set.insert(2))
                Benchmark.consume(set.remove(9))
            }
        }

        @Test
        func `__SetOrdered.remove(in:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.remove(in:)", expected: 0) {
                set.remove(in: .zero..<Self.orderedIndex)
                Benchmark.consume(set.insert(1))
            }
        }

        @Test
        func `__SetOrdered.remove(in:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.remove(in:)", expected: 0) {
                set.remove(in: .zero..<Self.orderedIndex)
                Benchmark.consume(set.insert(1))
            }
        }

        @Test
        func `__SetOrdered.removeAll(where:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.removeAll(where:)", expected: 0) {
                set.removeAll { $0 == 3 }
                Benchmark.consume(set.insert(3))
            }
        }

        @Test
        func `__SetOrdered.removeAll(where:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.removeAll(where:)", expected: 0) {
                set.removeAll { $0 == 3 }
                Benchmark.consume(set.insert(3))
            }
        }

        @Test
        func `__SetOrdered.replace(at:with:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.replace(at:with:)", expected: 0) {
                Benchmark.consume(set.replace(at: Self.orderedIndex, with: set[Self.orderedIndex]))
            }
        }

        @Test
        func `__SetOrdered.replace(at:with:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.replace(at:with:)", expected: 0) {
                Benchmark.consume(set.replace(at: Self.orderedIndex, with: set[Self.orderedIndex]))
            }
        }

        @Test
        func `__SetOrdered.swap(at:with:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.swap(at:with:)", expected: 0) {
                set.swap(at: .zero, with: Self.orderedIndex)
            }
        }

        @Test
        func `__SetOrdered.swap(at:with:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.swap(at:with:)", expected: 0) {
                set.swap(at: .zero, with: Self.orderedIndex)
            }
        }

        @Test
        func `__SetOrdered.move(at:to:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.move(at:to:)", expected: 0) {
                set.move(at: .zero, to: Self.orderedIndex)
            }
        }

        @Test
        func `__SetOrdered.move(at:to:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.move(at:to:)", expected: 0) {
                set.move(at: .zero, to: Self.orderedIndex)
            }
        }

        @Test
        func `__SetOrdered.reverse() by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.reverse()", expected: 0) {
                set.reverse()
            }
        }

        @Test
        func `__SetOrdered.reverse() shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.reverse()", expected: 0) {
                set.reverse()
            }
        }

        @Test
        func `__SetOrdered.shuffle(using:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.shuffle(using:)", expected: 0) {
                var generator = SystemRandomNumberGenerator()
                set.shuffle(using: &generator)
            }
        }

        @Test
        func `__SetOrdered.shuffle(using:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.shuffle(using:)", expected: 0) {
                var generator = SystemRandomNumberGenerator()
                set.shuffle(using: &generator)
            }
        }

        @Test
        func `__SetOrdered.partition(by:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.partition(by:)", expected: 0) {
                Benchmark.consume(set.partition { $0 == 1 })
            }
        }

        @Test
        func `__SetOrdered.partition(by:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.partition(by:)", expected: 0) {
                Benchmark.consume(set.partition { $0 == 1 })
            }
        }

        @Test
        func `__SetOrdered.sort() by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.sort()", expected: 1) {
                set.sort()
            }
        }

        @Test
        func `__SetOrdered.sort() shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.sort()", expected: 1) {
                set.sort()
            }
        }

        @Test
        func `__SetOrdered.sort(by:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.sort(by:)", expected: 1) {
                set.sort { $0 > $1 }
            }
        }

        @Test
        func `__SetOrdered.sort(by:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.sort(by:)", expected: 1) {
                set.sort { $0 > $1 }
            }
        }

        @Test
        func `__SetOrdered.contains(_:) by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.contains(_:)", expected: 0) {
                Benchmark.consume(set.contains(Self.orderedElement))
            }
        }

        @Test
        func `__SetOrdered.contains(_:) shared by hand`() {
            let set = Self.sharedOrdered()
            Self.record("__SetOrdered.contains(_:)", expected: 0) {
                Benchmark.consume(set.contains(Self.orderedElement))
            }
        }

        @Test
        func `__SetOrdered.index(of:) by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.index(of:)", expected: 0) { Benchmark.consume(set.index(of: Self.orderedElement)) }
        }

        @Test
        func `__SetOrdered.index(of:) shared by hand`() {
            let set = Self.sharedOrdered()
            Self.record("__SetOrdered.index(of:)", expected: 0) { Benchmark.consume(set.index(of: Self.orderedElement)) }
        }

        @Test
        func `__SetOrdered.remove(_:) by hand`() {
            var set = Self.plainOrdered()
            var element = 0
            Self.record("__SetOrdered.remove(_:)", expected: 0) {
                element += 1
                Benchmark.consume(set.remove(element))
            }
        }

        @Test
        func `__SetOrdered.remove(_:) shared by hand`() {
            var set = Self.sharedOrdered()
            var element = 0
            Self.record("__SetOrdered.remove(_:)", expected: 0) {
                element += 1
                Benchmark.consume(set.remove(element))
            }
        }

        @Test
        func `__SetOrdered.removeAll(capacity:) by hand`() {
            var set = Self.plainOrdered()
            Self.record("__SetOrdered.removeAll(capacity:)", expected: 0) { set.removeAll(capacity: .kept) }
            Benchmark.consume(set.count)
        }

        @Test
        func `__SetOrdered.removeAll(capacity:) shared by hand`() {
            var set = Self.sharedOrdered()
            Self.record("__SetOrdered.removeAll(capacity:)", expected: 6) { set.removeAll(capacity: .kept) }
            Benchmark.consume(set.count)
        }

        @Test
        func `__SetOrdered.forEach(_:) by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.forEach(_:)", expected: 0) { set.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `__SetOrdered.forEach(_:) shared by hand`() {
            let set = Self.sharedOrdered()
            Self.record("__SetOrdered.forEach(_:)", expected: 0) { set.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `__SetOrdered.clone() by hand`() {
            let set = Self.plainOrdered()
            Self.record("__SetOrdered.clone()", expected: 4) { Benchmark.consume(set.clone()) }
        }

        @Test
        func `__SetOrdered.clone() shared by hand`() {
            let set = Self.sharedOrdered()
            Self.record("__SetOrdered.clone()", expected: 6) { Benchmark.consume(set.clone()) }
        }

        @Test
        func `__SetOrdered.== by hand`() {
            let lhs = Self.sharedOrdered()
            let rhs = Self.sharedOrdered()
            Self.record("__SetOrdered.==(_:_:)", expected: 0) { Benchmark.consume(lhs == rhs) }
        }

        @Test
        func `__SetOrdered.hash(into:) by hand`() {
            let set = Self.sharedOrdered()
            Self.record("__SetOrdered.hash(into:)", expected: 0) {
                var hasher = Swift.Hasher()
                set.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `__SetOrdered.take() by hand`() {
            var first: __CountedOrderedSet<Swift.Int>? = Self.plainOrdered()
            var second: __CountedOrderedSet<Swift.Int>? = Self.plainOrdered()
            Self.record("__SetOrdered.take()", expected: 0) {
                if let set = first.take() {
                    Benchmark.consume(set.take())
                } else if let set = second.take() {
                    Benchmark.consume(set.take())
                }
            }
        }
    }
#endif
