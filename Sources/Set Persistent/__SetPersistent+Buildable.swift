#if Algebra
    public import Builder

    extension __SetPersistent: Buildable {

        @inlinable
        public mutating func add(_ element: consuming Element) {
            insert(element)
        }
    }
#endif
