#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Tree
    import Tree_Column

    extension Allocations {
        @Test
        func `__TreeColumn.Dynamic.init() creates the shared generational storage of its arena`() {
            // CEILING: the tree holds four objects: the slab of one slot, the free list, the generations and the shared box.
            Self.record("__TreeColumn.Dynamic.init()", expected: 4) { Benchmark.consume(__TreeColumn.Dynamic<Int>()) }
        }

        @Test
        func `__Tree.init() creates the shared generational storage of its column`() {
            // CEILING: the same four objects as `__TreeColumn.Dynamic.init()`, which it calls.
            Self.record("__Tree.init()", expected: 4) { Benchmark.consume(__Tree<__TreeColumn.Dynamic<Int>>()) }
        }
    }
#endif
