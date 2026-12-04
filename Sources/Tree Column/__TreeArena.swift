public import Buffer_Shared
public import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Pool
import Memory_Pool
public import Storage
public import Store
public import Tree

@usableFromInline
struct __TreeArena<Element: ~Copyable, ChildLinks>: ~Copyable {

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
}

extension __TreeArena where Element: ~Copyable {

    @usableFromInline
    typealias Slot = __TreeNode<Element, ChildLinks>

    @inlinable
    var count: Index<Element>.Count {
        Index<Element>.Count(UInt(Int(bitPattern: _column.withColumn { $0.count })))
    }

    @inlinable
    func handle(at position: __TreePosition) -> Store::Store.Generational.Handle? {
        let slot = Int(bitPattern: position.index)
        guard
            slot >= 0,
            let handle = _column.withColumn({ $0.handle(at: Index<Slot>(Ordinal(UInt(slot)))) }),
            UInt32(truncatingIfNeeded: handle.generation) == position.token
        else { return nil }
        return handle
    }

    @inlinable
    mutating func insert(
        _ element: consuming Element,
        links: consuming ChildLinks,
        parent: Store::Store.Generational.Handle?
    ) -> Store::Store.Generational.Handle {
        _column.withUnique(
            consuming: Slot(element: element, links: links, parentHandle: parent)
        ) { column, node -> Store::Store.Generational.Handle in
            if column.count == column.capacity {
                let doubled = Index<Slot>.Count(UInt(2 &* Int(bitPattern: column.capacity)))
                column.grow(to: doubled)
            }
            return column.insert(node)
        }
    }

    @inlinable
    mutating func remove(_ handle: Store::Store.Generational.Handle) -> Element {
        guard let node = _column.withUnique({ $0.remove(handle) }) else {

            preconditionFailure("__TreeArena: live handle failed to resolve on removal")
        }
        return node.element
    }

    @inlinable
    mutating func removeAll() {
        _column.withUnique { $0.removeAll() }
        rootHandle = nil
    }

    @inlinable
    func parent(of handle: Store::Store.Generational.Handle) -> Store::Store.Generational.Handle? {
        _column.withColumn { $0[handle].parentHandle }
    }

    @inlinable
    func withElement<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R {
        _column.withColumn { body($0[handle].element) }
    }

    @inlinable
    func links<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing ChildLinks) -> R
    ) -> R {
        _column.withColumn { body($0[handle].links) }
    }

    @inlinable
    mutating func links<R: ~Copyable>(
        mutatingAt handle: Store::Store.Generational.Handle,
        _ body: (inout ChildLinks) -> R
    ) -> R {
        _column.withUnique { body(&$0[handle].links) }
    }

    @inlinable
    mutating func withElement<R: ~Copyable>(
        mutatingAt handle: Store::Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R {
        _column.withUnique { body(&$0[handle].element) }
    }
}

extension __TreeArena: Copyable where Element: Copyable, ChildLinks: Copyable {}

extension __TreeArena: Sendable where Element: Sendable, ChildLinks: Sendable {}
