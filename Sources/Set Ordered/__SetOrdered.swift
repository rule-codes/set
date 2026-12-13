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
