public import Index

extension __Set where S: ~Copyable {

    public typealias `Protocol` = __SetProtocol
}

public protocol __SetProtocol: ~Copyable {

    associatedtype Element: Swift::Hashable & ~Copyable

    func contains(_ element: borrowing Element) -> Bool

    var count: Index<Element>.Count { get }
}

extension __Set.`Protocol` where Self: ~Copyable {

    @inlinable
    public var isEmpty: Bool { count == .zero }
}

@available(*, deprecated, renamed: "__SetProtocol")
public typealias Membership = __SetProtocol
