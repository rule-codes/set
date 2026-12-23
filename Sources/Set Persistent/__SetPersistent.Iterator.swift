#if Persistent
    public import Empty
    public import Hash_Trie

    extension __SetPersistent {

        // UNFROZEN: its state is how iteration walks the trie, which may change.
        public struct Iterator {

            @usableFromInline
            var base: Hash.Trie<Element, Empty<Element>>.Iterator

            @inlinable
            init(_ base: Hash.Trie<Element, Empty<Element>>.Iterator) {
                self.base = base
            }
        }
    }

    extension __SetPersistent.Iterator: Sendable where Element: Sendable {}

    extension __SetPersistent.Iterator: Swift::IteratorProtocol {

        @inlinable
        public mutating func next() -> Element? { base.next()?.key }
    }

    extension __SetPersistent: Swift::Sequence {

        @inlinable
        public var underestimatedCount: Int { trie.underestimatedCount }

        @inlinable
        public func makeIterator() -> Iterator { Iterator(trie.makeIterator()) }
    }
#endif
