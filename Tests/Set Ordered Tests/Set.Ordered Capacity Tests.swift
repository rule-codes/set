import Hash_Table
import Index
import Set
import Set_Ordered
import Tagged
import Testing

@Suite
struct `Set.Ordered Capacity Tests` {

    @Test
    func `a capacity past the address space is refused before a set is made`() {
        #expect(throws: (any Swift.Error).self) {
            _ = Set<Int>.Ordered(minimumCapacity: try .init(Index<Int>.Count(UInt(Int.max)))).count
        }
    }

    @Test
    func `a refused reserve leaves the set and its members`() {
        var set = Set<Int>.Ordered()
        set.insert(1)
        #expect(throws: (any Swift.Error).self) {
            set.reserve(minimum: try .init(Index<Int>.Count(UInt(Int.max))))
        }
        let held = set.contains(1)
        #expect(held)
    }
}
