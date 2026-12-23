#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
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
    }
#endif
