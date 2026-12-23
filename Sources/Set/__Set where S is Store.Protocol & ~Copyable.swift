public import Index
public import Store

public typealias __SetStorageIndex<Element: ~Copyable & ~Escapable> = Index::Index<Element>

extension __Set where S: Store.`Protocol` & ~Copyable {

    public typealias Index = __SetStorageIndex<S.Element>
}
