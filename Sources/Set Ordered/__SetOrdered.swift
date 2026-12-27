public import Buffer
public import Buffer_Linear
public import Buffer_Sharing
public import Cardinal
public import Hash_Table
public import Hash_Table_Indexed
public import Index
public import Memory
public import Storage
public import Tagged

@_documentation(visibility: public)
@frozen
public struct __SetOrdered<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var store: S

    @inlinable
    public init(store: consuming S) {
        self.store = store
    }
}

extension __SetOrdered: Copyable where S: Copyable {}

extension __SetOrdered: Sendable where S: Sendable & ~Copyable {}

extension __SetOrdered: Equatable where S: Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.store == rhs.store
    }
}

extension __SetOrdered: Hashable where S: Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(store)
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func insert<E: Swift::Hashable & ~Copyable>(_ element: consuming E) -> E?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.insert(element)
    }

    @inlinable
    @discardableResult
    public mutating func insert<E: Swift::Hashable & ~Copyable>(_ element: consuming E) -> E?
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        store.modify(consuming: element) { column, element in
            column.insert(element)
        }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public func contains<E: Swift::Hashable & ~Copyable>(_ element: borrowing E) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.contains(element)
    }

    @inlinable
    public func contains<E: Swift::Hashable & ~Copyable>(_ element: borrowing E) -> Bool
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        store.read { $0.contains(element) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public func index<E: Swift::Hashable & ~Copyable>(of element: borrowing E) -> Index<E>?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {

        store.position(of: element)
    }

    @inlinable
    public func index<E: Swift::Hashable & ~Copyable>(of element: borrowing E) -> Index<E>?
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {

        store.read { $0.position(of: element) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public mutating func remove<E: Swift::Hashable & ~Copyable>(_ element: borrowing E) -> E?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.remove(element)
    }

    @inlinable
    public mutating func remove<E: Swift::Hashable & ~Copyable>(_ element: borrowing E) -> E?
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        store.modify { $0.remove(element) }
    }

    @inlinable
    public mutating func removeAll<E: Swift::Hashable & ~Copyable>(capacity retention: Buffer<E>.Retention = .kept)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        switch retention {
        case .kept: store.removeAll(capacity: .kept)
        case .released: store.removeAll(capacity: .released)
        }
    }

    @inlinable
    public mutating func removeAll<E: Swift::Hashable & SendableMetatype>(
        capacity retention: Buffer<E>.Retention = .kept
    )
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        let capacity: Index<E>.Count = retention == .kept ? store.capacity : .zero
        self.store = .init(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>(
                minimumCapacity: capacity
            )
        )
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public func forEach<E: Swift::Hashable & ~Copyable>(_ body: (borrowing E) -> Void)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.forEach(body)
    }

    @inlinable
    public func forEach<E: Swift::Hashable & ~Copyable>(_ body: (borrowing E) -> Void)
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        store.read { $0.forEach(body) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public func clone<E: Swift::Hashable>() -> Self
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        Self(store: store.clone())
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public consuming func take() -> S {
        store
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public init<E: Swift::Hashable & ~Copyable>(minimumCapacity: Tagged<E, Cardinal> = .zero)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        self.init(store: S(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<E: Swift::Hashable & SendableMetatype>(
        minimumCapacity: Tagged<E, Cardinal> = .zero
    )
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        self.init(
            store: .init(
                Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>(
                    minimumCapacity: minimumCapacity
                )
            )
        )
    }

    @inlinable
    public init<E: Swift::Hashable & SendableMetatype & ~Copyable>(
        minimumCapacity: Tagged<E, Cardinal> = .zero
    )
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        self.init(
            store: .init(
                Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>(
                    minimumCapacity: minimumCapacity
                )
            )
        )
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public func withSpan<E: Swift::Hashable & ~Copyable, R: ~Copyable, Failure: Swift::Error>(
        _ body: (Swift::Span<E>) throws(Failure) -> R
    ) throws(Failure) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        try store.withSpan(body)
    }

    @inlinable
    public func withSpan<E: Swift::Hashable & ~Copyable, R: ~Copyable, Failure: Swift::Error>(
        _ body: (Swift::Span<E>) throws(Failure) -> R
    ) throws(Failure) -> R
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        try store.read { column throws(Failure) -> R in try column.withSpan(body) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public mutating func reserve<E: Swift::Hashable & ~Copyable>(minimum minimumCapacity: Tagged<E, Cardinal>)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.reserve(minimum: minimumCapacity)
    }

    @inlinable
    public mutating func reserve<E: Swift::Hashable & ~Copyable>(minimum minimumCapacity: Tagged<E, Cardinal>)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.reserve(minimum: minimumCapacity) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func insert<E: Swift::Hashable & ~Copyable>(_ element: consuming E, at position: Index<E>) -> E?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.insert(element, at: position)
    }

    @inlinable
    @discardableResult
    public mutating func insert<E: Swift::Hashable & ~Copyable>(_ element: consuming E, at position: Index<E>) -> E?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify(consuming: element) { column, element in
            column.insert(element, at: position)
        }
    }

    @inlinable
    @discardableResult
    public mutating func replace<E: Swift::Hashable & ~Copyable>(
        at position: Index<E>,
        with replacement: consuming E
    ) -> E?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        guard holds(position), store[position] == replacement else { return nil }
        return store.replace(at: position, with: replacement)
    }

    @inlinable
    @discardableResult
    public mutating func replace<E: Swift::Hashable & ~Copyable>(
        at position: Index<E>,
        with replacement: consuming E
    ) -> E?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify(consuming: replacement) { column, replacement in
            guard position < column.count.map(Ordinal.init), column[position] == replacement else { return nil }
            return column.replace(at: position, with: replacement)
        }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func remove<E: Swift::Hashable & ~Copyable>(at position: Index<E>) -> E?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        guard holds(position) else { return nil }
        return store.remove(at: position)
    }

    @inlinable
    @discardableResult
    public mutating func remove<E: Swift::Hashable & ~Copyable>(at position: Index<E>) -> E?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        guard holds(position) else { return nil }
        return store.modify { $0.remove(at: position) }
    }

    @inlinable
    public mutating func remove<E: Swift::Hashable & ~Copyable>(in bounds: Swift::Range<Index<E>>) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        guard bounds.upperBound <= store.count.map(Ordinal.init) else { return false }
        store.remove(in: bounds)
        return true
    }

    @inlinable
    public mutating func remove<E: Swift::Hashable & ~Copyable>(in bounds: Swift::Range<Index<E>>) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        guard bounds.upperBound <= store.count.map(Ordinal.init) else { return false }
        store.modify { $0.remove(in: bounds) }
        return true
    }

    @inlinable
    public mutating func removeAll<E: Swift::Hashable & ~Copyable>(where shouldBeRemoved: (borrowing E) -> Bool)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.removeAll(where: shouldBeRemoved)
    }

    @inlinable
    public mutating func removeAll<E: Swift::Hashable & ~Copyable>(where shouldBeRemoved: (borrowing E) -> Bool)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.removeAll(where: shouldBeRemoved) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public mutating func swap<E: Swift::Hashable & ~Copyable>(at i: Index<E>, with j: Index<E>) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        guard holds(i), holds(j) else { return false }
        store.swap(at: i, with: j)
        return true
    }

    @inlinable
    public mutating func swap<E: Swift::Hashable & ~Copyable>(at i: Index<E>, with j: Index<E>) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        guard holds(i), holds(j) else { return false }
        store.modify { $0.swap(at: i, with: j) }
        return true
    }

    @inlinable
    public mutating func move<E: Swift::Hashable & ~Copyable>(at source: Index<E>, to destination: Index<E>) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        guard holds(source), holds(destination) else { return false }
        store.move(at: source, to: destination)
        return true
    }

    @inlinable
    public mutating func move<E: Swift::Hashable & ~Copyable>(at source: Index<E>, to destination: Index<E>) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        guard holds(source), holds(destination) else { return false }
        store.modify { $0.move(at: source, to: destination) }
        return true
    }

    @inlinable
    public mutating func reverse<E: Swift::Hashable & ~Copyable>()
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.reverse()
    }

    @inlinable
    public mutating func reverse<E: Swift::Hashable & ~Copyable>()
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.reverse() }
    }

    @inlinable
    public mutating func shuffle<E: Swift::Hashable & ~Copyable>(using generator: inout some RandomNumberGenerator)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.shuffle(using: &generator)
    }

    @inlinable
    public mutating func shuffle<E: Swift::Hashable & ~Copyable>(using generator: inout some RandomNumberGenerator)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.shuffle(using: &generator) }
    }
}

extension __SetOrdered where S: ~Copyable {

    @inlinable
    public mutating func sort<E: Swift::Hashable & ~Copyable>(
        by areInIncreasingOrder: (borrowing E, borrowing E) -> Bool
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.sort(by: areInIncreasingOrder)
    }

    @inlinable
    public mutating func sort<E: Swift::Hashable & ~Copyable>(
        by areInIncreasingOrder: (borrowing E, borrowing E) -> Bool
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.sort(by: areInIncreasingOrder) }
    }

    @inlinable
    public mutating func sort<E: Swift::Hashable & Swift::Comparable & ~Copyable>()
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.sort()
    }

    @inlinable
    public mutating func sort<E: Swift::Hashable & Swift::Comparable & ~Copyable>()
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.sort() }
    }

    @inlinable
    public mutating func partition<E: Swift::Hashable & ~Copyable>(
        by belongsInSecondPartition: (borrowing E) -> Bool
    ) -> Index<E>
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        store.partition(by: belongsInSecondPartition)
    }

    @inlinable
    public mutating func partition<E: Swift::Hashable & ~Copyable>(
        by belongsInSecondPartition: (borrowing E) -> Bool
    ) -> Index<E>
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared {
        store.modify { $0.partition(by: belongsInSecondPartition) }
    }
}
