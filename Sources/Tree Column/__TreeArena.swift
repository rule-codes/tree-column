public import Index
public import Memory
public import Buffer_Sharing
public import Storage
public import Store
public import Tree

@usableFromInline
struct __TreeArena<Element: ~Copyable, ChildLinks>: ~Copyable {

    @usableFromInline
    typealias Slot = __TreeNode<Element, ChildLinks>

    @usableFromInline
    var _column: Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>>.Shared

    @usableFromInline
    var rootHandle: Store::Store.Generational.Handle?

    @inlinable
    package init() {
        self._column = .init(Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>.create(slotCapacity: 1))
        self.rootHandle = nil
    }

    @inlinable
    package init() where Element: Copyable, ChildLinks: Copyable {
        self._column = .init(Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>.create(slotCapacity: 1))
        self.rootHandle = nil
    }

    @inlinable
    package init(minimumCapacity: Index<Element>.Count) {
        let slots = Index<Slot>.Count(UInt(Swift::max(Int(bitPattern: minimumCapacity), 1)))
        self._column = .init(Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>.create(slotCapacity: slots))
        self.rootHandle = nil
    }

    @inlinable
    package init(minimumCapacity: Index<Element>.Count)
    where Element: Copyable, ChildLinks: Copyable {
        let slots = Index<Slot>.Count(UInt(Swift::max(Int(bitPattern: minimumCapacity), 1)))
        self._column = .init(Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>.create(slotCapacity: slots))
        self.rootHandle = nil
    }

    @inlinable
    package var count: Index<Element>.Count {
        Index<Element>.Count(UInt(Int(bitPattern: _column.read { $0.count })))
    }

    @inlinable
    package func liveHandle(_ position: __TreePosition) -> Store::Store.Generational.Handle? {
        let slot = Int(bitPattern: position.index)
        guard
            slot >= 0,
            let handle = _column.read({ $0.handle(at: Index<Slot>(Ordinal(UInt(slot)))) }),
            UInt32(truncatingIfNeeded: handle.generation) == position.token
        else { return nil }
        return handle
    }

    @inlinable
    package mutating func insertNode(
        _ element: consuming Element,
        links: consuming ChildLinks,
        parent: Store::Store.Generational.Handle?
    ) -> Store::Store.Generational.Handle {
        _column.modify(
            consuming: Slot(element: element, links: links, parentHandle: parent)
        ) { column, node -> Store::Store.Generational.Handle in
            if column.count == column.capacity {
                let doubled = Index<Slot>.Count(UInt(2 &* Int(bitPattern: column.capacity)))
                column.reserve(minimum: doubled)
            }
            return column.insert(node)
        }
    }

    @inlinable
    package mutating func removeNode(_ handle: Store::Store.Generational.Handle) -> Element {
        guard let node = _column.modify({ $0.remove(handle) }) else {

            preconditionFailure("__TreeArena: live handle failed to resolve on removal")
        }
        return node.element
    }

    @inlinable
    package mutating func removeAll() {
        _column.modify { $0.removeAll() }
        rootHandle = nil
    }

    @inlinable
    package func parentHandle(of handle: Store::Store.Generational.Handle) -> Store::Store.Generational.Handle? {
        _column.read { $0[handle].parentHandle }
    }

    @inlinable
    package func withElement<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R {
        _column.read { body($0[handle].element) }
    }

    @inlinable
    package func withLinks<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing ChildLinks) -> R
    ) -> R {
        _column.read { body($0[handle].links) }
    }

    @inlinable
    package mutating func withLinksMut<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (inout ChildLinks) -> R
    ) -> R {
        _column.modify { body(&$0[handle].links) }
    }

    @inlinable
    package mutating func withElementMut<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R {
        _column.modify { body(&$0[handle].element) }
    }
}

extension __TreeArena: Copyable where Element: Copyable, ChildLinks: Copyable {}

extension __TreeArena: Sendable where Element: Sendable, ChildLinks: Sendable {}
