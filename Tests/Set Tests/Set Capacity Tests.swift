import Hash_Table
import Index
import Set
import Tagged
import Testing

@Suite
struct `Set Capacity Tests` {

    @Test
    func `a capacity past the address space is refused before a set is made`() {
        #expect(throws: (any Swift.Error).self) {
            _ = Set<Int>(minimumCapacity: try .init(Index<Int>.Count(UInt(Int.max)))).count
        }
    }
}
