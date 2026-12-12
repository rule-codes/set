#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import Iterator
    import Set_Algebra
    import Testing

    typealias __CountedFixtureIterator = Iterator.Chunk<Swift.Int>

    struct __CountedFixture: __Set.`Protocol`, Iterable, Buildable {
        @_implements(Iterable,Iterator)
        typealias IterableIterator = __CountedFixtureIterator

        var elements: [Swift.Int]

        init() { self.elements = [] }

        init(_ elements: [Swift.Int]) { self.elements = elements }

        func contains(_ element: borrowing Swift.Int) -> Swift.Bool { elements.contains(copy element) }

        var count: Index<Swift.Int>.Count { Index<Swift.Int>.Count(Swift.UInt(elements.count)) }

        @_lifetime(borrow self)
        borrowing func makeIterator() -> __CountedFixtureIterator { __CountedFixtureIterator(elements.span) }

        mutating func add(_ element: consuming Swift.Int) {
            let needle = copy element
            guard !elements.contains(needle) else { return }
            elements.append(element)
        }
    }

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let lhs = __CountedFixture([1, 2, 3])
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let rhs = __CountedFixture([2, 3, 4])

        @Test
        func `union(_:) by hand`() {
            Self.record("__Set.`Protocol`.union(_:)", expected: 3) { Benchmark.consume(Self.lhs.union(Self.rhs)) }
        }

        @Test
        func `intersection(_:) by hand`() {
            Self.record("__Set.`Protocol`.intersection(_:)", expected: 2) {
                Benchmark.consume(Self.lhs.intersection(Self.rhs))
            }
        }

        @Test
        func `subtracting(_:) by hand`() {
            Self.record("__Set.`Protocol`.subtracting(_:)", expected: 1) {
                Benchmark.consume(Self.lhs.subtracting(Self.rhs))
            }
        }

        @Test
        func `symmetricDifference(_:) by hand`() {
            Self.record("__Set.`Protocol`.symmetricDifference(_:)", expected: 2) {
                Benchmark.consume(Self.lhs.symmetricDifference(Self.rhs))
            }
        }

        @Test
        func `isDisjoint(with:) by hand`() {
            Self.record("__Set.`Protocol`.isDisjoint(with:)", expected: 0) {
                Benchmark.consume(Self.lhs.isDisjoint(with: Self.rhs))
            }
        }

        @Test
        func `isSubset(of:) by hand`() {
            Self.record("__Set.`Protocol`.isSubset(of:)", expected: 0) { Benchmark.consume(Self.lhs.isSubset(of: Self.rhs)) }
        }

        @Test
        func `isSuperset(of:) by hand`() {
            Self.record("__Set.`Protocol`.isSuperset(of:)", expected: 0) {
                Benchmark.consume(Self.lhs.isSuperset(of: Self.rhs))
            }
        }

        @Test
        func `isStrictSubset(of:) by hand`() {
            Self.record("__Set.`Protocol`.isStrictSubset(of:)", expected: 0) {
                Benchmark.consume(Self.lhs.isStrictSubset(of: Self.rhs))
            }
        }

        @Test
        func `isStrictSuperset(of:) by hand`() {
            Self.record("__Set.`Protocol`.isStrictSuperset(of:)", expected: 0) {
                Benchmark.consume(Self.lhs.isStrictSuperset(of: Self.rhs))
            }
        }

        @Test
        func `isEqual(to:) by hand`() {
            Self.record("__Set.`Protocol`.isEqual(to:)", expected: 0) { Benchmark.consume(Self.lhs.isEqual(to: Self.rhs)) }
        }

        @Test
        func `powerset() by hand`() {
            Self.record("__Set.`Protocol`.powerset()", expected: 0) { Benchmark.consume(Self.lhs.powerset().top.count) }
        }
    }
#endif
