public import Set

extension __Set where S: ~Copyable {

    public typealias Ordered = __SetOrdered<S>
}
