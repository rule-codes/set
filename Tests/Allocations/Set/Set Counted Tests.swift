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
    import Storage
    import Tagged
    import Testing

    typealias __CountedSharedSet<E: Swift.Hashable & ~Swift.Copyable> =
        __Set<Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared>

    struct __CountedToken: ~Swift.Copyable, Swift.Hashable {
        let value: Swift.Int

        static func == (lhs: borrowing Self, rhs: borrowing Self) -> Swift.Bool { lhs.value == rhs.value }

        func hash(into hasher: inout Swift.Hasher) { hasher.combine(value) }
    }

    struct __CountedMembership: __Set.`Protocol` {
        let elements: [Swift.Int]

        func contains(_ element: borrowing Swift.Int) -> Swift.Bool { elements.contains(copy element) }

        var count: Index<Swift.Int>.Count { Index<Swift.Int>.Count(Swift.UInt(elements.count)) }
    }

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let setCapacity = Tagged<Swift.Int, Cardinal>(16 as Swift.UInt)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let setElement: Swift.Int = 2
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let membership = __CountedMembership(elements: [1, 2])

        static func plainSet() -> Set::Set<Swift.Int> {
            var set = Set::Set<Swift.Int>(minimumCapacity: Self.setCapacity)
            for element in 1...3 { set.insert(element) }
            return set
        }

        static func sharedSet() -> __CountedSharedSet<Swift.Int> {
            var set = __CountedSharedSet<Swift.Int>(minimumCapacity: Self.setCapacity)
            for element in 1...3 { set.insert(element) }
            return set
        }

        @Test
        func `__Set.init(minimumCapacity:) by hand`() {
            Self.record(
                "__Set.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 4
            ) {
                Benchmark.consume(Set::Set<Swift.Int>(minimumCapacity: Self.setCapacity))
            }
        }

        @Test
        func `__Set.init(minimumCapacity:) shared by hand`() {
            Self.record(
                "__Set.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable & SendableMetatype, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 6
            ) {
                Benchmark.consume(__CountedSharedSet<Swift.Int>(minimumCapacity: Self.setCapacity))
            }
        }

        @Test
        func `__Set.init(minimumCapacity:) shared noncopyable by hand`() {
            Self.record(
                "__Set.init(minimumCapacity: Tagged<E, Cardinal>) where E: Hashable & SendableMetatype, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 3
            ) {
                let set = __CountedSharedSet<__CountedToken>(minimumCapacity: .zero)
                Benchmark.consume(set.isEmpty)
            }
        }

        @Test
        func `__Set.count by hand`() {
            let set = Self.plainSet()
            Self.record("__Set.count", expected: 0) { Benchmark.consume(set.count) }
        }

        @Test
        func `__Set.isEmpty by hand`() {
            let set = Self.plainSet()
            Self.record("__Set.isEmpty", expected: 0) { Benchmark.consume(set.isEmpty) }
        }

        @Test
        func `__Set.capacity by hand`() {
            let set = Self.plainSet()
            Self.record("__Set.capacity", expected: 0) { Benchmark.consume(set.capacity) }
        }

        @Test
        func `__Set.insert(_:) by hand`() {
            var set = Set::Set<Swift.Int>(minimumCapacity: Self.setCapacity)
            var element = 0
            Self.record(
                "__Set.insert(_: E) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 0
            ) {
                element += 1
                Benchmark.consume(set.insert(element))
            }
        }

        @Test
        func `__Set.insert(_:) shared by hand`() {
            var set = __CountedSharedSet<Swift.Int>(minimumCapacity: Self.setCapacity)
            var element = 0
            Self.record(
                "__Set.insert(_: E) where E: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 0
            ) {
                element += 1
                Benchmark.consume(set.insert(element))
            }
        }

        @Test
        func `__Set.contains(_:) by hand`() {
            let set = Self.plainSet()
            Self.record(
                "__Set.contains(_: E) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 0
            ) { Benchmark.consume(set.contains(Self.setElement)) }
        }

        @Test
        func `__Set.contains(_:) shared by hand`() {
            let set = Self.sharedSet()
            Self.record(
                "__Set.contains(_: E) where E: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 0
            ) { Benchmark.consume(set.contains(Self.setElement)) }
        }

        @Test
        func `__Set.remove(_:) by hand`() {
            var set = Self.plainSet()
            var element = 0
            Self.record(
                "__Set.remove(_: E) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 0
            ) {
                element += 1
                Benchmark.consume(set.remove(element))
            }
        }

        @Test
        func `__Set.remove(_:) shared by hand`() {
            var set = Self.sharedSet()
            var element = 0
            Self.record(
                "__Set.remove(_: E) where E: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 0
            ) {
                element += 1
                Benchmark.consume(set.remove(element))
            }
        }

        @Test
        func `__Set.removeAll(capacity:) by hand`() {
            var set = Self.plainSet()
            Self.record(
                "__Set.removeAll(capacity: Buffer<E>.Retention) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 0
            ) { set.removeAll(capacity: .kept) }
            Benchmark.consume(set.count)
        }

        @Test
        func `__Set.removeAll(capacity:) shared by hand`() {
            var set = Self.sharedSet()
            Self.record(
                "__Set.removeAll(capacity: Buffer<E>.Retention) where E: Hashable & SendableMetatype, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 6
            ) { set.removeAll(capacity: .kept) }
            Benchmark.consume(set.count)
        }

        @Test
        func `__Set.forEach(_:) by hand`() {
            let set = Self.plainSet()
            Self.record(
                "__Set.forEach(_: (borrowing E) -> Void) where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 0
            ) { set.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `__Set.forEach(_:) shared by hand`() {
            let set = Self.sharedSet()
            Self.record(
                "__Set.forEach(_: (borrowing E) -> Void) where E: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared",
                expected: 0
            ) { set.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `__Set.clone() by hand`() {
            let set = Self.plainSet()
            Self.record(
                "__Set.clone() where E: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>",
                expected: 4
            ) { Benchmark.consume(set.clone()) }
        }

        @Test
        func `__Set.clone() shared by hand`() {
            let set = Self.sharedSet()
            Self.record(
                "__Set.clone() where S: Copyable, S: Store.Protocol",
                expected: 6
            ) { Benchmark.consume(set.clone()) }
        }

        @Test
        func `__Set.take() by hand`() {
            var first: Set::Set<Swift.Int>? = Self.plainSet()
            var second: Set::Set<Swift.Int>? = Self.plainSet()
            Self.record("__Set.take()", expected: 0) {
                if let set = first.take() {
                    Benchmark.consume(set.take())
                } else if let set = second.take() {
                    Benchmark.consume(set.take())
                }
            }
        }

        @Test
        func `__Set.Protocol.isEmpty by hand`() {
            Self.record("__Set.`Protocol`.isEmpty", expected: 0) { Benchmark.consume(Self.membership.isEmpty) }
        }
    }
#endif
