#if Persistent
    public import Set
    public import Store

    extension __Set where S: Store.`Protocol` & ~Copyable, S.Element: Swift::Hashable & Copyable {

        public typealias Persistent = __SetPersistent<S.Element>
    }
#endif
