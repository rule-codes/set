#if Persistent
    public import Empty
    public import Hash_Trie
    public import Index
    public import Set

    @_documentation(visibility: public)
    @frozen
    public struct __SetPersistent<Element: Swift::Hashable> {

        public var trie: Hash.Trie<Element, Empty<Element>>

        @inlinable
        public init(trie: Hash.Trie<Element, Empty<Element>>) {
            self.trie = trie
        }

        @inlinable
        public init() {
            self.init(trie: .init())
        }
    }

    extension __SetPersistent: Sendable where Element: Sendable {}

    extension __SetPersistent: Equatable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool { lhs.trie == rhs.trie }
    }

    extension __SetPersistent: Hashable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            hasher.combine(trie)
        }
    }

    extension __SetPersistent: __SetProtocol {

        @inlinable
        public var count: Index<Element>.Count { trie.count }

        @inlinable
        public func contains(_ element: borrowing Element) -> Bool {
            trie.contains(key: copy element)
        }
    }

    extension __SetPersistent {

        @inlinable
        @discardableResult
        public mutating func insert(_ element: Element) -> Element? {
            guard !trie.contains(key: element) else { return element }
            trie.insert(key: element, value: Empty())
            return nil
        }

        @inlinable
        @discardableResult
        public mutating func remove(_ element: Element) -> Element? {
            guard let held = trie.entry(key: element) else { return nil }
            trie.remove(key: element)
            return held.key
        }

        @inlinable
        public mutating func removeAll() {
            self = Self()
        }
    }

    extension __SetPersistent {

        @inlinable
        public func union(_ other: Self) -> Self { Self(trie: trie.algebra.union(other.trie)) }

        @inlinable
        public func intersection(_ other: Self) -> Self { Self(trie: trie.algebra.intersection(other.trie)) }

        @inlinable
        public func subtracting(_ other: Self) -> Self { Self(trie: trie.algebra.subtract(other.trie)) }

        @inlinable
        public func symmetric(difference other: Self) -> Self {
            Self(trie: trie.algebra.symmetric.difference(other.trie))
        }
    }

    extension __SetPersistent {

        @inlinable
        public func isDisjoint(with other: Self) -> Bool { trie.algebra.isDisjoint(with: other.trie) }

        @inlinable
        public func isSubset(of other: Self) -> Bool { trie.algebra.isSubset(of: other.trie) }

        @inlinable
        public func isSuperset(of other: Self) -> Bool { other.isSubset(of: self) }

        @inlinable
        public func isStrictSubset(of other: Self) -> Bool { count < other.count && isSubset(of: other) }

        @inlinable
        public func isStrictSuperset(of other: Self) -> Bool { other.isStrictSubset(of: self) }

        @inlinable
        public func isEqual(to other: Self) -> Bool { self == other }
    }
#endif
