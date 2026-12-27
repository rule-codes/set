public import Buffer
public import Index
public import Store

extension __SetOrdered where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public var count: Index<S.Element>.Count { store.count }

    @inlinable
    public var isEmpty: Bool { store.isEmpty }

    @inlinable
    public var capacity: Index<S.Element>.Count { store.capacity }
}

extension __SetOrdered where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    package func holds(_ index: Index<S.Element>) -> Bool {
        index < store.count.map(Ordinal.init)
    }

    @inlinable
    public subscript(unchecked index: Index<S.Element>) -> S.Element {
        _read {
            precondition(holds(index), "Set.Ordered: the index must be below the count")
            yield store[index]
        }
    }
}

extension __SetOrdered
where S: ~Copyable, S.Element: Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public subscript(index: Index<S.Element>) -> S.Element? {
        holds(index) ? store[index] : nil
    }

    @inlinable
    public var first: S.Element? {
        self[.zero]
    }

    @inlinable
    public var last: S.Element? {
        guard !isEmpty else { return nil }
        return store[count.subtract.saturating(.one).map(Ordinal.init)]
    }
}

extension __SetOrdered where S: Copyable, S: Store.`Protocol` {

    @inlinable
    public borrowing func clone() -> Self {
        var result = copy self
        result.store.unshare()
        return result
    }
}
