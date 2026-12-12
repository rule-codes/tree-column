#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Tree
    import Tree_Column

    extension Allocations {
        @Test
        func `__TreeColumn.Dynamic.init() creates the shared generational storage of its arena`() {
            // CEILING: the arena creates a shared generational storage of one slot; the storage and memory packages make the allocations.
            Self.record("__TreeColumn.Dynamic.init()", expected: 14) { Benchmark.consume(__TreeColumn.Dynamic<Int>()) }
        }
    }
#endif
