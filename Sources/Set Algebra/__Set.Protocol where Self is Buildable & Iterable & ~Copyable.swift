#if Algebra
    public import Builder
    public import Initialization
    public import Iterator
    public import Set

    extension __Set.`Protocol`
    where
        Self: Buildable & Iterable & ~Copyable,
        Element: Copyable,
        Self.Failure == Never,
        Self.Iterator.Element == Element,
        Self.Iterator.Failure == Never
    {

        @inlinable

        public func union<Other: __Set.`Protocol` & Iterable & ~Copyable>(
            _ other: borrowing Other
        ) -> Self
        where
            Other.Element == Element,
            Other.Iterator.Element == Element,
            Other.Iterator.Failure == Never
        {
            var result = Self()
            self.forEach { element in result.add(copy element) }
            other.forEach { element in result.add(copy element) }
            return result
        }

        @inlinable

        public func intersection<Other: __Set.`Protocol` & Iterable & ~Copyable>(
            _ other: borrowing Other
        ) -> Self
        where
            Other.Element == Element,
            Other.Iterator.Element == Element,
            Other.Iterator.Failure == Never
        {
            var result = Self()
            self.forEach { element in
                if other.contains(element) { result.add(copy element) }
            }
            return result
        }

        @inlinable

        public func subtracting<Other: __Set.`Protocol` & Iterable & ~Copyable>(
            _ other: borrowing Other
        ) -> Self
        where
            Other.Element == Element,
            Other.Iterator.Element == Element,
            Other.Iterator.Failure == Never
        {
            var result = Self()
            self.forEach { element in
                if !other.contains(element) { result.add(copy element) }
            }
            return result
        }

        @inlinable
        // swift-linter:disable:next compound identifier
        // REASON: the name of Swift.SetAlgebra.symmetricDifference(_:); a set type that adopts this protocol and SetAlgebra answers both with one method.
        public func symmetricDifference<Other: __Set.`Protocol` & Iterable & ~Copyable>(
            _ other: borrowing Other
        ) -> Self
        where
            Other.Element == Element,
            Other.Iterator.Element == Element,
            Other.Iterator.Failure == Never
        {
            var result = Self()
            self.forEach { element in
                if !other.contains(element) { result.add(copy element) }
            }
            other.forEach { element in
                if !self.contains(element) { result.add(copy element) }
            }
            return result
        }
    }
#endif
