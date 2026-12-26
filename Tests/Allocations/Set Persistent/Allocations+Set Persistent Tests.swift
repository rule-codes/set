#if (os(macOS) || os(Linux)) && !DEBUG
    import Algebra
    import Benchmark
    import Builder
    import Iterator
    import Set_Persistent
    import Testing

    extension Allocations {

        @Test
        func `Set Persistent counted by hand`() {
            var set = __SetPersistent<Int>()
            for member in 0..<100 { set.insert(member) }
            var copy = set
            copy.insert(100)
            Self.record("__SetPersistent.contains(_:)", expected: 0) { Benchmark.consume(set.contains(50)) }
            Self.record("__SetPersistent.count", expected: 0) { Benchmark.consume(set.count) }
            Self.record("__SetPersistent.isEqual(to:)", expected: 0) { Benchmark.consume(set.isEqual(to: set)) }
            Self.record("__SetPersistent.isStrictSubset(of:)", expected: 0) {
                Benchmark.consume(copy.isStrictSubset(of: set))
            }
        }

        @Test
        func `Set Persistent members and algebra counted by hand`() {
            var set = __SetPersistent<Int>()
            var other = __SetPersistent<Int>()
            set.insert(1)
            other.insert(1)
            Self.record("__SetPersistent.add(_:)", expected: 0) {
                set.add(1)
            }
            Self.record("__SetPersistent.insert(_:)", expected: 0) {
                Benchmark.consume(set.insert(1))
            }
            Self.record("__SetPersistent.remove(_:)", expected: 0) {
                Benchmark.consume(set.remove(9))
            }
            Self.record("__SetPersistent.removeAll()", expected: 0) {
                var emptied = set
                emptied.removeAll()
                Benchmark.consume(emptied.count)
            }
            Self.record("__SetPersistent.==(_:_:)", expected: 0) {
                Benchmark.consume(set == other)
            }
            Self.record("__SetPersistent.hash(into:)", expected: 0) {
                var hasher = Hasher()
                set.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("__SetPersistent.underestimatedCount", expected: 0) {
                Benchmark.consume(set.underestimatedCount)
            }
            Self.record("__SetPersistent.makeIterator()", expected: 0) {
                let iterator: __SetPersistent<Int>.Iterator = set.makeIterator()
                Benchmark.consume(iterator)
            }
            Self.record("__SetPersistent.Iterator.next()", expected: 0) {
                var iterator: __SetPersistent<Int>.Iterator = set.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("__SetPersistent.iterableMakeIterator()", expected: 0) {
                _ = set.iterableMakeIterator()
            }
            Self.record("__SetPersistent.union(_:)", expected: 0) {
                Benchmark.consume(set.union(other))
            }
            Self.record("__SetPersistent.intersection(_:)", expected: 0) {
                Benchmark.consume(set.intersection(other))
            }
            Self.record("__SetPersistent.subtracting(_:)", expected: 0) {
                Benchmark.consume(set.subtracting(other))
            }
            Self.record("__SetPersistent.symmetric(difference:)", expected: 0) {
                Benchmark.consume(set.symmetric(difference: other))
            }
            Self.record("__SetPersistent.isDisjoint(with:)", expected: 0) {
                Benchmark.consume(set.isDisjoint(with: other))
            }
            Self.record("__SetPersistent.isSubset(of:)", expected: 0) {
                Benchmark.consume(set.isSubset(of: other))
            }
            Self.record("__SetPersistent.isSuperset(of:)", expected: 0) {
                Benchmark.consume(set.isSuperset(of: other))
            }
            Self.record("__SetPersistent.isStrictSuperset(of:)", expected: 0) {
                Benchmark.consume(set.isStrictSuperset(of: other))
            }
            Self.record("__SetPersistent.powerset()", expected: 0) {
                Benchmark.consume(set.powerset())
            }
        }
    }
#endif
