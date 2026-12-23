#if Algebra && Persistent
    public import Algebra
    public import Iterator

    extension __SetPersistent: Iterable {

        @_implements(Iterable,Iterator)
        public typealias IterableIterator = Iterator::Iterator.Materializing<Iterator::Iterator.Standard<Iterator>>

        @inlinable
        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        public borrowing func iterableMakeIterator() -> IterableIterator {
            IterableIterator(.init(makeIterator()))
        }
    }

    extension __SetPersistent {

        @inlinable
        public func powerset() -> Algebra.Lattice<Self> {
            .init(
                bottom: Self(),
                join: { $0.union($1) },
                top: self,
                meet: { $0.intersection($1) }
            )
        }
    }
#endif
