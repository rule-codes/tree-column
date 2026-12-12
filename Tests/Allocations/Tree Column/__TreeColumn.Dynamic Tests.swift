#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Tree_Column

    extension Allocations {
        @Test
        func `__TreeColumn.Dynamic.init() creates the shared generational storage of its arena`() {
            Self.record("__TreeColumn.Dynamic.init()", expected: 14) { Benchmark.consume(__TreeColumn.Dynamic<Int>()) }
        }
    }
#endif
