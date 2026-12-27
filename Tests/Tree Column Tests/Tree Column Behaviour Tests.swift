import Tagged
import Testing
import Tree
import Tree_Column

enum `Tree Column Behaviour Tests` {}

extension `Tree Column Behaviour Tests` {
    @Suite
    struct `Tree column behaviour` {
        @Test
        func `an empty tree has no root and no nodes`() {
            let tree = TreeColumn<Int>()
            #expect(tree.isEmpty)
            #expect(tree.count == 0)
            #expect(tree.root == nil)
        }

        @Test
        func `inserted values are read back at their positions`() throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            let left = try tree.insert(1, at: .child(of: root, at: 0))
            let right = try tree.insert(2, at: .child(of: root, at: 1))
            #expect(tree.count == 3)
            #expect(tree.peek(at: root) == 0)
            #expect(tree.peek(at: left) == 1)
            #expect(tree.peek(at: right) == 2)
        }

        @Test
        func `removing an interior subtree frees exactly that subtree`() throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            let left = try tree.insert(1, at: .child(of: root, at: 0))
            let right = try tree.insert(2, at: .child(of: root, at: 1))
            let grandchild = try tree.insert(3, at: .child(of: left, at: 0))
            try tree.prune(at: left)
            #expect(tree.count == 2)
            #expect(tree.peek(at: root) == 0)
            #expect(tree.peek(at: right) == 2)
            #expect(tree.peek(at: left) == nil)
            #expect(tree.peek(at: grandchild) == nil)
        }

        @Test
        func `removing the root empties the tree`() throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            _ = try tree.insert(1, at: .child(of: root, at: 0))
            try tree.prune(at: root)
            #expect(tree.isEmpty)
            #expect(tree.root == nil)
        }

        @Test
        func `changing a copy leaves the original as it was`() throws {
            var tree = try TreeColumn<Int>(minimumCapacity: 4)
            let root = try tree.insert(1, at: .root)
            var copy = tree
            copy.modify(at: root) { $0 = 2 }
            #expect(tree.peek(at: root) == 1)
            #expect(copy.peek(at: root) == 2)
        }

        @Test
        func `a second root insertion is refused`() throws {
            var tree = TreeColumn<Int>()
            _ = try tree.insert(0, at: .root)
            #expect(throws: (any Swift.Error).self) {
                _ = try tree.insert(1, at: .root)
            }
        }

        @Test
        func `a value is changed in place and its parent and children are found`() throws {
            var tree = try TreeColumn<Int>(minimumCapacity: 4)
            let root = try tree.insert(0, at: .root)
            let child = try tree.insert(1, at: .child(of: root, at: 0))
            tree.modify(at: child) { $0 = 10 }
            #expect(tree.peek(at: child) == 10)
            #expect(tree.parent(of: child) == root)
            #expect(tree._child(of: root, at: 0) == child)
            #expect(tree._child(of: root, at: 1) == nil)
            #expect(!tree.isLeaf(root))
            #expect(tree.isLeaf(child))
        }

        @Test
        func `a removed child leaves its place to the next one, and its parent can go when the last is gone`() throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            let left = try tree.insert(1, at: .child(of: root, at: 0))
            let right = try tree.insert(2, at: .child(of: root, at: 1))
            _ = try tree.insert(3, at: .child(of: left, at: 0))
            try tree.prune(at: left)
            #expect(tree._child(of: root, at: 0) == right)
            #expect(tree._child(of: root, at: 1) == nil)
            #expect(try tree.remove(at: right) == 2)
            #expect(tree.isLeaf(root))
            #expect(try tree.remove(at: root) == 0)
            #expect(tree.isEmpty)
        }

        @Test(arguments: [2, 18_446_744_073_709_551_615] as [__TreeColumn.Dynamic<Int>.Address])
        func `a child past the next free place is refused and nothing is inserted`(
            address: __TreeColumn.Dynamic<Int>.Address
        ) throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            let child = try tree.insert(1, at: .child(of: root, at: 0))
            #expect(throws: __TreePosition.Error.childIndexOutOfBounds) {
                try tree.insert(2, at: .child(of: root, at: address))
            }
            #expect(tree.count == 2)
            #expect(tree._child(of: root, at: 0) == child)
            #expect(tree._child(of: root, at: address) == nil)
        }

        @Test
        func `a node is linked at the next free place and nowhere past it`() {
            var storage = __TreeColumn.Dynamic<Int>()
            let root = storage._insertNode(0, parent: nil)
            let child = storage._insertNode(1, parent: root)
            let past = storage._linkChild(child, to: root, at: 1)
            let outside = storage._linkChild(child, to: root, at: 18_446_744_073_709_551_615)
            #expect(!past)
            #expect(!outside)
            #expect(storage._childCount(at: root) == 0)
            let linked = storage._linkChild(child, to: root, at: 0)
            #expect(linked)
            #expect(storage._childHandle(at: root, address: 0) == child)
        }

        @Test
        func `clearing a tree removes every node and keeps it usable`() throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            tree.clear()
            #expect(tree.isEmpty)
            #expect(tree.peek(at: root) == nil)
            _ = try tree.insert(1, at: .root)
            #expect(tree.count == 1)
        }

        @Test
        func `the handle of a removed node gives nothing and links nothing`() throws {
            var tree = TreeColumn<Int>()
            let root = try tree.insert(0, at: .root)
            let child = try tree.insert(1, at: .child(of: root, at: 0))
            let parent = try #require(tree._liveHandle(root))
            let handle = try #require(tree._liveHandle(child))
            try tree.remove(at: child)

            #expect(tree._withElement(at: handle) { $0 } == nil)
            #expect(tree._childCount(at: handle) == nil)
            #expect(tree._storage._childHandle(at: handle, address: 0) == nil)
            #expect(throws: __TreeError.invalidPosition) { try tree._storage._validateLink(to: handle, at: 0) }
            let linked = tree._storage._linkChild(handle, to: parent, at: 0)
            #expect(!linked)
            #expect(tree._childCount(at: parent) == 0)
        }

        @Test
        func `a capacity that does not fit in the address space is refused`() {
            #expect(throws: __TreeError.invalidCapacity) {
                _ = try TreeColumn<Int>(minimumCapacity: 9_223_372_036_854_775_807).count
            }
        }
    }
}

extension `Tree Column Behaviour Tests` {
    struct Token: ~Copyable {
        let number: Int
    }

    @Suite
    struct `A tree column of values that cannot be copied` {
        @Test
        func `an empty one holds no nodes, and an inserted value is read back`() throws {
            var tree = TreeColumn<Token>()
            let empty = tree.isEmpty
            #expect(empty)
            let root = try tree.insert(Token(number: 1), at: .root)
            let number = tree.peek(at: root) { $0.number }
            #expect(number == 1)
        }

        @Test
        func `one made with a capacity starts empty and takes values`() throws {
            var tree = try TreeColumn<Token>(minimumCapacity: 4)
            let empty = tree.isEmpty
            #expect(empty)
            _ = try tree.insert(Token(number: 2), at: .root)
            let count = tree.count
            #expect(count == 1)
        }
    }
}
