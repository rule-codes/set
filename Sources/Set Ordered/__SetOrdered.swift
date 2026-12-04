public import Buffer
public import Buffer_Linear
public import Buffer_Sharing
public import Hash_Table
public import Hash_Table_Indexed
public import Index
public import Memory
public import Storage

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

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    // swift-linter:disable:next bool public parameter
    // REASON: the deprecated forwarder keeps the old signature for one landing; `removeAll(capacity:)` replaces it.
    public mutating func removeAll<E: Swift::Hashable & ~Copyable>(keepingCapacity: Bool)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear> {
        removeAll(capacity: keepingCapacity ? .kept : .released)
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

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    // swift-linter:disable:next bool public parameter
    // REASON: the deprecated forwarder keeps the old signature for one landing; `removeAll(capacity:)` replaces it.
    public mutating func removeAll<E: Swift::Hashable & SendableMetatype>(keepingCapacity: Bool)
    where
        S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Linear>>.Shared
    {
        removeAll(capacity: keepingCapacity ? .kept : .released)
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
