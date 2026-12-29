import Buffer
import Buffer_Linear
import Buffer_Sharing
import Buffer_Test_Support
import Hash_Table
import Hash_Table_Indexed
import Index
import Memory
import Ordinal
import Set
import Set_Ordered
import Storage
import Tagged
import Testing

private struct Generator: RandomNumberGenerator {
    var random: Model.Random

    mutating func next() -> UInt64 { random.next() }

    mutating func below(_ bound: Int) -> Int { Int.random(in: 0..<bound, using: &self) }
}

private func slot<E: ~Copyable & ~Escapable>(_ number: Int) -> Index<E> {
    Index<E>(_unchecked: Ordinal(UInt(number)))
}

private enum Operation: CaseIterable {
    case insert, insertHeld, remove, removeRange, removeWhere
    case swap, move, sort, reverse, shuffle, partition, replace
}

private struct Key: Swift::Hashable, Swift::Comparable {
    let id: Int
    var note = 0

    func hash(into hasher: inout Hasher) { hasher.combine(id / 4) }

    static func == (lhs: Key, rhs: Key) -> Bool { lhs.id == rhs.id }

    static func < (lhs: Key, rhs: Key) -> Bool { lhs.id < rhs.id }
}

private typealias Column<E: Swift::Hashable & ~Copyable> =
    Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>
private typealias Unique = __SetOrdered<Column<Key>>
private typealias Shared = __SetOrdered<Buffer<Column<Key>>.Shared>

private struct UniqueStream: ~Copyable {
    var held = Unique()
    var model: [Key] = []
    var generator: Generator
    var next = 0
}

extension UniqueStream {
    mutating func apply(_ operation: Operation) -> Bool {
        let place = generator.below(model.count + 1)
        if operation == .insert {
            let key = Key(id: next)
            next += 1
            model.insert(key, at: place)
            return held.insert(key, at: slot(place)) == nil
        }
        guard !model.isEmpty else { return true }
        let first = generator.below(model.count)
        let second = generator.below(model.count)
        switch operation {
        case .insert:
            return false

        case .insertHeld:
            var key = model[first]
            key.note = -1
            return held.insert(key, at: slot(place))?.note == -1

        case .remove:
            return held.remove(at: slot(first)) == model.remove(at: first)

        case .removeRange:
            let bounds = min(first, place)..<max(first, place)
            model.removeSubrange(bounds)
            return held.remove(in: slot(bounds.lowerBound)..<slot(bounds.upperBound))

        case .removeWhere:
            let remainder = generator.below(7)
            held.removeAll { $0.id % 7 == remainder }
            model.removeAll { $0.id % 7 == remainder }

        case .swap:
            model.swapAt(first, second)
            return held.swap(at: slot(first), with: slot(second))

        case .move:
            model.insert(model.remove(at: first), at: second)
            return held.move(at: slot(first), to: slot(second))

        case .sort:
            if first % 2 == 0 {
                held.sort()
                model.sort()
            } else {
                held.sort { $0.id > $1.id }
                model.sort { $0.id > $1.id }
            }

        case .reverse:
            held.reverse()
            model.reverse()

        case .shuffle:
            held.shuffle(using: &generator)
            return adopt(from: 0)

        case .partition:
            let pivot = held.partition { $0.id % 3 == 0 }
            let kept = model.filter { $0.id % 3 != 0 }
            model = kept + model.filter { $0.id % 3 == 0 }
            return pivot == slot(kept.count) && adopt(from: kept.count)

        case .replace:
            let note = model[first].note
            model[first].note += 1
            return held.replace(at: slot(first), with: model[first])?.note == note
        }
        return true
    }

    func order() -> [Key] {
        var order: [Key] = []
        held.forEach { order.append($0) }
        return order
    }

    mutating func adopt(from start: Int) -> Bool {
        let order = order()
        guard order.count == model.count, order[start...].sorted() == model[start...].sorted() else { return false }
        model.replaceSubrange(start..., with: order[start...])
        return true
    }

    func isCoherent() -> Bool {
        guard order().map({ [$0.id, $0.note] }) == model.map({ [$0.id, $0.note] }) else { return false }
        for (offset, key) in model.enumerated() {
            let position = held.index(of: key)
            guard position == slot(offset) else { return false }
        }
        return true
    }
}

private struct SharedStream: ~Copyable {
    var held = Shared()
    var model: [Key] = []
    var generator: Generator
    var next = 0
}

extension SharedStream {
    mutating func apply(_ operation: Operation) -> Bool {
        let place = generator.below(model.count + 1)
        if operation == .insert {
            let key = Key(id: next)
            next += 1
            model.insert(key, at: place)
            return held.insert(key, at: slot(place)) == nil
        }
        guard !model.isEmpty else { return true }
        let first = generator.below(model.count)
        let second = generator.below(model.count)
        switch operation {
        case .insert:
            return false

        case .insertHeld:
            var key = model[first]
            key.note = -1
            return held.insert(key, at: slot(place))?.note == -1

        case .remove:
            return held.remove(at: slot(first)) == model.remove(at: first)

        case .removeRange:
            let bounds = min(first, place)..<max(first, place)
            model.removeSubrange(bounds)
            return held.remove(in: slot(bounds.lowerBound)..<slot(bounds.upperBound))

        case .removeWhere:
            let remainder = generator.below(7)
            held.removeAll { $0.id % 7 == remainder }
            model.removeAll { $0.id % 7 == remainder }

        case .swap:
            model.swapAt(first, second)
            return held.swap(at: slot(first), with: slot(second))

        case .move:
            model.insert(model.remove(at: first), at: second)
            return held.move(at: slot(first), to: slot(second))

        case .sort:
            if first % 2 == 0 {
                held.sort()
                model.sort()
            } else {
                held.sort { $0.id > $1.id }
                model.sort { $0.id > $1.id }
            }

        case .reverse:
            held.reverse()
            model.reverse()

        case .shuffle:
            held.shuffle(using: &generator)
            return adopt(from: 0)

        case .partition:
            let pivot = held.partition { $0.id % 3 == 0 }
            let kept = model.filter { $0.id % 3 != 0 }
            model = kept + model.filter { $0.id % 3 == 0 }
            return pivot == slot(kept.count) && adopt(from: kept.count)

        case .replace:
            let note = model[first].note
            model[first].note += 1
            return held.replace(at: slot(first), with: model[first])?.note == note
        }
        return true
    }

    func order() -> [Key] {
        var order: [Key] = []
        held.forEach { order.append($0) }
        return order
    }

    mutating func adopt(from start: Int) -> Bool {
        let order = order()
        guard order.count == model.count, order[start...].sorted() == model[start...].sorted() else { return false }
        model.replaceSubrange(start..., with: order[start...])
        return true
    }

    func isCoherent() -> Bool {
        guard order().map({ [$0.id, $0.note] }) == model.map({ [$0.id, $0.note] }) else { return false }
        for (offset, key) in model.enumerated() {
            let position = held.index(of: key)
            guard position == slot(offset) else { return false }
        }
        return true
    }
}

@Suite
struct `__SetOrdered Tests` {

    @Test(arguments: Model.seeds(default: [0x5EED_0001, 0xC0FF_EE42]))
    func `every edit by position agrees with an array, and every key is found after it`(seed: UInt64) {
        var stream = UniqueStream(generator: Generator(random: Model.Random(seed: seed)))
        for step in 0..<300 {
            let drawn = stream.generator.below(Operation.allCases.count * 2)
            let operation = drawn < Operation.allCases.count ? Operation.allCases[drawn] : .insert
            let agrees = stream.apply(operation)
            let isCoherent = stream.isCoherent()
            #expect(agrees && isCoherent, "step \(step), \(operation)")
            guard agrees, isCoherent else { return }
        }
    }

    @Test(arguments: Model.seeds(default: [0x5EED_0001, 0xC0FF_EE42]))
    func `every edit by position of a shared set agrees with an array and leaves its copy as it was`(seed: UInt64) {
        var stream = SharedStream(generator: Generator(random: Model.Random(seed: seed)))
        for step in 0..<300 {
            let drawn = stream.generator.below(Operation.allCases.count * 2)
            let operation = drawn < Operation.allCases.count ? Operation.allCases[drawn] : .insert
            let copy = SharedStream(held: stream.held, model: stream.model, generator: stream.generator)
            let agrees = stream.apply(operation)
            let isCoherent = stream.isCoherent() && copy.isCoherent()
            #expect(agrees && isCoherent, "step \(step), \(operation)")
            guard agrees, isCoherent else { return }
        }
    }

    @Test
    func `the span holds the members in their order`() {
        var held = Shared()
        for id in [2, 0, 1] { held.insert(Key(id: id)) }
        let ids = held.withSpan { span in
            var ids: [Int] = []
            for index in span.indices { ids.append(span[index].id) }
            return ids
        }
        #expect(ids == [2, 0, 1])
    }

    @Test
    func `reserving a capacity keeps the order, and a copy keeps its own`() {
        var held = Shared()
        for id in 0..<10 { held.insert(Key(id: id)) }
        let copy = held
        held.reserve(minimum: .init(clamping: Index<Key>.Count(UInt(100))))
        #expect(held.capacity >= Index<Key>.Count(UInt(100)))
        #expect(copy.capacity < Index<Key>.Count(UInt(100)))
        #expect(held.index(of: Key(id: 7)) == slot(7))
        #expect(held.count == copy.count)
    }

    @Test
    func `the unique set keeps its order through reserving, and its span shows it`() {
        var held = Unique()
        for id in [2, 0, 1] { held.insert(Key(id: id)) }
        held.reserve(minimum: .init(clamping: Index<Key>.Count(UInt(100))))
        #expect(held.capacity >= Index<Key>.Count(UInt(100)))
        let ids = held.withSpan { span in
            var ids: [Int] = []
            for index in span.indices { ids.append(span[index].id) }
            return ids
        }
        #expect(ids == [2, 0, 1])
    }

    @Test
    func `an insert in place keeps the capacity while some is left`() {
        var made = Unique(minimumCapacity: .init(clamping: 16))
        let capacity = made.capacity
        var next = 0
        while made.count < capacity {
            made.insert(Key(id: next), at: .zero)
            next += 1
        }
        #expect(made.capacity == capacity)
        #expect(made.first?.id == next - 1)
    }

    @Test
    func `an insert past the end appends`() {
        var made = Shared()
        made.insert(Key(id: 1), at: slot(9))
        made.insert(Key(id: 0), at: slot(9))
        #expect(made.index(of: Key(id: 0)) == slot(1))
    }

    @Test
    func `an edit at a position that holds no member is refused and changes nothing`() {
        var held = Unique()
        for id in 0..<3 { held.insert(Key(id: id)) }
        for (inside, outside) in [(0, 3), (2, 3), (1, 9)] {
            #expect(held.remove(at: slot(outside)) == nil)
            let removed = held.remove(in: slot(inside)..<slot(outside + 1))
            let swapped = held.swap(at: slot(inside), with: slot(outside))
            let swappedBack = held.swap(at: slot(outside), with: slot(inside))
            let moved = held.move(at: slot(inside), to: slot(outside))
            let movedBack = held.move(at: slot(outside), to: slot(inside))
            #expect(!removed && !swapped && !swappedBack && !moved && !movedBack)
            #expect(held.replace(at: slot(outside), with: Key(id: 0)) == nil)
        }
        #expect(held.withSpan { [$0[0].id, $0[1].id, $0[2].id] } == [0, 1, 2])
        #expect(held.count == Index<Key>.Count(UInt(3)))
    }

    @Test
    func `a shared set refuses an edit at a position that holds no member and changes nothing`() {
        var held = Shared()
        for id in 0..<3 { held.insert(Key(id: id)) }
        for (inside, outside) in [(0, 3), (2, 3), (1, 9)] {
            #expect(held.remove(at: slot(outside)) == nil)
            let removed = held.remove(in: slot(inside)..<slot(outside + 1))
            let swapped = held.swap(at: slot(inside), with: slot(outside))
            let swappedBack = held.swap(at: slot(outside), with: slot(inside))
            let moved = held.move(at: slot(inside), to: slot(outside))
            let movedBack = held.move(at: slot(outside), to: slot(inside))
            #expect(!removed && !swapped && !swappedBack && !moved && !movedBack)
            #expect(held.replace(at: slot(outside), with: Key(id: 0)) == nil)
        }
        #expect(held.withSpan { [$0[0].id, $0[1].id, $0[2].id] } == [0, 1, 2])
        #expect(held.count == Index<Key>.Count(UInt(3)))
    }

    @Test
    func `a replacement that is another member than the one at the position is refused`() {
        var unique = Unique()
        var shared = Shared()
        for id in 0..<3 {
            unique.insert(Key(id: id))
            shared.insert(Key(id: id))
        }
        #expect(unique.replace(at: slot(1), with: Key(id: 2, note: 5)) == nil)
        #expect(shared.replace(at: slot(1), with: Key(id: 2, note: 5)) == nil)
        #expect(unique[slot(1)] == Key(id: 1) && unique[slot(2)]?.note == 0)
        #expect(shared[slot(1)] == Key(id: 1) && shared[slot(2)]?.note == 0)
    }

    @Test
    func `shuffling changes the order and keeps every member at the position it is found at`() {
        var unique = UniqueStream(generator: Generator(random: Model.Random(seed: 0x5EED)))
        var shared = SharedStream(generator: Generator(random: Model.Random(seed: 0x5EED)))
        for id in 0..<20 {
            unique.held.insert(Key(id: id))
            shared.held.insert(Key(id: id))
        }
        let before = unique.order()
        unique.held.shuffle(using: &unique.generator)
        shared.held.shuffle(using: &shared.generator)
        unique.model = unique.order()
        shared.model = shared.order()
        #expect(unique.model != before && unique.model.sorted() == before)
        #expect(shared.model == unique.model)
        let isCoherent = unique.isCoherent() && shared.isCoherent()
        #expect(isCoherent)
    }

    @Test
    func `removing all members of a shared set keeps its capacity or releases it, as asked`() {
        var held = Shared(minimumCapacity: .init(clamping: 64))
        held.insert(Key(id: 0))
        let capacity = held.capacity
        held.removeAll(capacity: .kept)
        #expect(held.isEmpty)
        #expect(held.capacity >= capacity)
        held.insert(Key(id: 0))
        held.removeAll(capacity: .released)
        #expect(held.isEmpty)
        #expect(held.capacity < capacity)
    }

    @Test
    func `a clone of a shared set has a store of its own, where a copy shares it`() {
        var held = Shared()
        held.insert(Key(id: 0))
        var copied = held.take()
        var cloned = held.clone().take()
        let copyIsUnique = copied.isUnique
        let cloneIsUnique = cloned.isUnique
        #expect(!copyIsUnique)
        #expect(cloneIsUnique)
        #expect(held.count == Index<Key>.Count(UInt(1)))
    }

    @Test
    func `a member that left its position is not replaced there`() {
        var unique = Unique(minimumCapacity: .init(clamping: 16))
        var shared = Shared(minimumCapacity: .init(clamping: 16))
        for id in 0..<3 {
            unique.insert(Key(id: id))
            shared.insert(Key(id: id))
        }
        #expect(unique.remove(at: slot(2)) == Key(id: 2))
        #expect(shared.remove(at: slot(2)) == Key(id: 2))
        #expect(unique.replace(at: slot(2), with: Key(id: 2)) == nil)
        #expect(shared.replace(at: slot(2), with: Key(id: 2)) == nil)
        #expect(unique.count == Index<Key>.Count(UInt(2)))
        #expect(shared.count == Index<Key>.Count(UInt(2)))
    }

    @Test
    func `the subscript gives nothing at the count and past it`() {
        var held = Unique()
        #expect(held[slot(0)] == nil)
        held.insert(Key(id: 4))
        #expect(held[slot(0)] == Key(id: 4))
        #expect(held[slot(1)] == nil)
        #expect(held[slot(9)] == nil)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test
        func `the unchecked subscript stops at the count`() async {
            await #expect(processExitsWith: .failure) {
                var held = Unique(minimumCapacity: .init(clamping: 16))
                held.insert(Key(id: 0))
                _ = held[unchecked: slot(1)].id
            }
        }
    #endif
}
