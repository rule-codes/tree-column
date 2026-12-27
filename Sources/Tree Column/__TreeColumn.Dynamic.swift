public import Index
public import Store
public import Tree

extension __TreeColumn {

    public struct Dynamic<Element: ~Copyable>: ~Copyable {

        @usableFromInline
        var _arena: __TreeArena<Element, [Store::Store.Generational.Handle]>

        @inlinable
        public init() { _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>() }

        @inlinable
        public init(minimumCapacity: Index<Element>.Count) throws(__TreePosition.Error) {
            _arena = try __TreeArena<Element, [Store::Store.Generational.Handle]>(
                minimumCapacity: minimumCapacity
            )
        }

        @inlinable
        public init() where Element: Copyable {
            _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>()
        }

        @inlinable
        public init(minimumCapacity: Index<Element>.Count) throws(__TreePosition.Error) where Element: Copyable {
            _arena = try __TreeArena<Element, [Store::Store.Generational.Handle]>(
                minimumCapacity: minimumCapacity
            )
        }
    }
}

extension __TreeColumn.Dynamic where Element: ~Copyable {

    public typealias Address = Index<Self>
}

extension __TreeColumn.Dynamic: __TreeStorage where Element: ~Copyable {

    @inlinable
    public var _count: Index<Element>.Count { _arena.count }

    @inlinable
    public var _rootHandle: Store::Store.Generational.Handle? {
        get { _arena.rootHandle }
        set { _arena.rootHandle = newValue }
    }

    @inlinable
    public func _liveHandle(_ position: __TreePosition) -> Store::Store.Generational.Handle? {
        _arena.handle(at: position)
    }

    @inlinable
    public mutating func _insertNode(
        _ element: consuming Element,
        parent: Store::Store.Generational.Handle?
    ) -> Store::Store.Generational.Handle {
        _arena.insert(element, links: [], parent: parent)
    }

    @inlinable
    public mutating func _removeNode(_ handle: Store::Store.Generational.Handle) -> Element? {
        _arena.remove(handle)
    }

    @inlinable
    public mutating func _removeAll() { _arena.removeAll() }

    @inlinable
    public func _parentHandle(of handle: Store::Store.Generational.Handle) -> Store::Store.Generational.Handle? {
        _arena.parent(of: handle)
    }

    @inlinable
    public func _withElement<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R? {
        _arena.withElement(at: handle, body)
    }

    @inlinable
    public mutating func _withElementMut<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R? {
        _arena.withElement(mutatingAt: handle, body)
    }

    @inlinable
    public func _childHandle(
        at handle: Store::Store.Generational.Handle,
        address index: Index<Self>
    ) -> Store::Store.Generational.Handle? {
        let i = Int(bitPattern: index)
        return _arena.links(at: handle) { (i >= 0 && i < $0.count) ? $0[i] : nil }.flatMap { $0 }
    }

    @inlinable
    public func _validateLink(
        to parent: Store::Store.Generational.Handle,
        at index: Index<Self>
    ) throws(__TreePosition.Error) {
        let i = Int(bitPattern: index)
        guard let childCount = _arena.links(at: parent, { $0.count }) else { throw .invalidPosition }
        guard i >= 0, i <= childCount else { throw .childIndexOutOfBounds }
    }

    @inlinable
    @discardableResult
    public mutating func _linkChild(
        _ child: Store::Store.Generational.Handle,
        to parent: Store::Store.Generational.Handle,
        at index: Index<Self>
    ) -> Bool {
        let i = Int(bitPattern: index)
        return _arena.contains(child)
            && _arena.links(mutatingAt: parent) { links in
                guard i >= 0, i <= links.count else { return false }
                links.insert(child, at: i)
                return true
            } == true
    }

    @inlinable
    public mutating func _unlinkChild(
        _ child: Store::Store.Generational.Handle,
        from parent: Store::Store.Generational.Handle
    ) {
        _ = _arena.links(mutatingAt: parent) {
            if let position = $0.firstIndex(of: child) { $0.remove(at: position) }
        }
    }

    @inlinable
    public func _childCount(at handle: Store::Store.Generational.Handle) -> Index<Element>.Count? {
        _arena.links(at: handle) { Index<Element>.Count(UInt($0.count)) }
    }

    @inlinable
    public func _forEachChild(
        at handle: Store::Store.Generational.Handle,
        _ body: (Store::Store.Generational.Handle) -> Void
    ) {
        _ = _arena.links(at: handle) { links in
            for index in links.indices { body(links[index]) }
        }
    }
}

extension __TreeColumn.Dynamic: Copyable where Element: Copyable {}

extension __TreeColumn.Dynamic: Sendable where Element: Sendable {}

extension __Tree where S: ~Copyable {

    @inlinable
    public init<Element: ~Copyable>() where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: __TreeColumn.Dynamic<Element>())
    }

    @inlinable
    public init<Element: ~Copyable>(minimumCapacity: Index::Index<Element>.Count) throws(__TreePosition.Error)
    where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: try __TreeColumn.Dynamic<Element>(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<Element>() where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: __TreeColumn.Dynamic<Element>())
    }

    @inlinable
    public init<Element>(minimumCapacity: Index::Index<Element>.Count) throws(__TreePosition.Error)
    where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: try __TreeColumn.Dynamic<Element>(minimumCapacity: minimumCapacity))
    }
}
