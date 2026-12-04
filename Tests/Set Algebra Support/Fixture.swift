#if Algebra
    public import Index
    public import Iterator
    public import Set_Algebra

    @_documentation(visibility: internal)
    public typealias __FixtureIterator<Element: ~Copyable> = Iterator.Chunk<Element>

    public struct Fixture<Element: Swift::Hashable & Copyable> {
        @usableFromInline
        var elements: [Element]

        @inlinable
        public init(_ elements: some Swift::Sequence<Element>) {
            var unique: [Element] = []
            for element in elements where !unique.contains(where: { $0 == element }) {
                unique.append(element)
            }
            self.elements = unique
        }
    }

    extension Fixture: __Set.`Protocol` {
        @inlinable
        public func contains(_ element: borrowing Element) -> Bool {
            let needle = copy element
            return elements.contains(where: { $0 == needle })
        }

        @inlinable
        public var count: Index<Element>.Count {
            Index<Element>.Count(Swift::UInt(elements.count))
        }
    }

    extension Fixture: Iterable {
        @_implements(Iterable,Iterator)
        public typealias IterableIterator = __FixtureIterator<Element>

        @_lifetime(borrow self)
        @inlinable
        public borrowing func makeIterator() -> __FixtureIterator<Element> {
            __FixtureIterator(elements.span)
        }
    }

    extension Fixture: Buildable {
        @inlinable
        public init() {
            self.elements = []
        }

        @inlinable
        public mutating func add(_ element: consuming Element) {
            let needle = copy element
            guard !elements.contains(where: { $0 == needle }) else { return }
            elements.append(element)
        }
    }
#endif
