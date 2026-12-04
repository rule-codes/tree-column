public import Index
import Storage
public import Store
public import Tree

extension __TreeColumn {

    public struct Dynamic<Element: ~Copyable>: ~Copyable {

        @usableFromInline
        var _arena: __TreeArena<Element, [Store::Store.Generational.Handle]>

        @inlinable
        public init() { _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>() }

        @inlinable
        public init(minimumCapacity: Index<Element>.Count) {
            _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>(
                minimumCapacity: minimumCapacity
            )
        }

        @inlinable
        public init() where Element: Copyable {
            _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>()
        }

        @inlinable
        public init(minimumCapacity: Index<Element>.Count) where Element: Copyable {
            _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>(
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
        _arena.liveHandle(position)
    }

    @inlinable
    public mutating func _insertNode(
        _ element: consuming Element,
        parent: Store::Store.Generational.Handle?
    ) -> Store::Store.Generational.Handle {
        _arena.insertNode(element, links: [], parent: parent)
    }

    @inlinable
    public mutating func _removeNode(_ handle: Store::Store.Generational.Handle) -> Element {
        _arena.removeNode(handle)
    }

    @inlinable
    public mutating func _removeAll() { _arena.removeAll() }

    @inlinable
    public func _parentHandle(of handle: Store::Store.Generational.Handle) -> Store::Store.Generational.Handle? {
        _arena.parentHandle(of: handle)
    }

    @inlinable
    public func _withElement<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R {
        _arena.withElement(at: handle, body)
    }

    @inlinable
    public mutating func _withElementMut<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R {
        _arena.withElementMut(at: handle, body)
    }

    @inlinable
    public func _childHandle(
        at handle: Store::Store.Generational.Handle,
        address index: Index<Self>
    ) -> Store::Store.Generational.Handle? {
        let i = Int(bitPattern: index)
        return _arena.withLinks(at: handle) { (i >= 0 && i < $0.count) ? $0[i] : nil }
    }

    @inlinable
    public func _validateLink(
        to parent: Store::Store.Generational.Handle,
        at index: Index<Self>
    ) throws(__TreePosition.Error) {
        let i = Int(bitPattern: index)
        let childCount = _arena.withLinks(at: parent) { $0.count }
        guard i >= 0, i <= childCount else { throw .childIndexOutOfBounds }
    }

    @inlinable
    public mutating func _linkChild(
        _ child: Store::Store.Generational.Handle,
        to parent: Store::Store.Generational.Handle,
        at index: Index<Self>
    ) {
        let i = Int(bitPattern: index)
        _arena.withLinksMut(at: parent) { $0.insert(child, at: i) }
    }

    @inlinable
    public mutating func _unlinkChild(
        _ child: Store::Store.Generational.Handle,
        from parent: Store::Store.Generational.Handle
    ) {
        _arena.withLinksMut(at: parent) {
            if let position = $0.firstIndex(of: child) { $0.remove(at: position) }
        }
    }

    @inlinable
    public func _childCount(at handle: Store::Store.Generational.Handle) -> Index<Element>.Count {
        Index<Element>.Count(UInt(_arena.withLinks(at: handle) { $0.count }))
    }

    @inlinable
    public func _forEachChild(
        at handle: Store::Store.Generational.Handle,
        _ body: (Store::Store.Generational.Handle) -> Void
    ) {
        _arena.withLinks(at: handle) { links in
            links.indices.forEach { index in body(links[index]) }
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
    public init<Element: ~Copyable>(minimumCapacity: Index::Index<Element>.Count)
    where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: __TreeColumn.Dynamic<Element>(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<Element>() where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: __TreeColumn.Dynamic<Element>())
    }

    @inlinable
    public init<Element>(minimumCapacity: Index::Index<Element>.Count)
    where S == __TreeColumn.Dynamic<Element> {
        self.init(storage: __TreeColumn.Dynamic<Element>(minimumCapacity: minimumCapacity))
    }
}
