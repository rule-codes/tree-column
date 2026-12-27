#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import Testing
    import Tree
    import Tree_Column

    private struct Unique: ~Copyable {}

    extension Allocations {
        @Test
        func `__TreeColumn.Dynamic.init() creates the shared generational storage of its arena`() {
            // CEILING: the tree holds four objects: the slab of one slot, the free list, the generations and the shared box.
            Self.record("__TreeColumn.Dynamic.init()", expected: 4) { Benchmark.consume(__TreeColumn.Dynamic<Unique>()) }
        }

        @Test
        func `__TreeColumn.Dynamic.init() of copyable values creates the same storage`() {
            // CEILING: the same four objects as for values that cannot be copied.
            Self.record("__TreeColumn.Dynamic.init() where Element: Copyable", expected: 4) {
                Benchmark.consume(__TreeColumn.Dynamic<Int>())
            }
        }

        @Test
        func `__TreeColumn.Dynamic.init(minimumCapacity:) creates one storage of that capacity`() {
            // CEILING: the same four objects as `__TreeColumn.Dynamic.init()`, the slab holding four slots.
            Self.record("__TreeColumn.Dynamic.init(minimumCapacity: Index<Element>.Count)", expected: 4) {
                do { Benchmark.consume(try __TreeColumn.Dynamic<Unique>(minimumCapacity: Index<Unique>.Count(UInt(4)))) } catch {}
            }
            Self.record(
                "__TreeColumn.Dynamic.init(minimumCapacity: Index<Element>.Count) where Element: Copyable",
                expected: 4
            ) {
                do { Benchmark.consume(try __TreeColumn.Dynamic<Int>(minimumCapacity: Index<Int>.Count(UInt(4)))) } catch {}
            }
        }

        @Test
        func `__Tree.init() creates the shared generational storage of its column`() {
            // CEILING: the same four objects as `__TreeColumn.Dynamic.init()`, which it calls.
            Self.record("__Tree.init()", expected: 4) { Benchmark.consume(__Tree<__TreeColumn.Dynamic<Int>>()) }
        }

        @Test
        func `__Tree.init(minimumCapacity:) creates one storage of that capacity`() {
            // CEILING: the same four objects as `__TreeColumn.Dynamic.init(minimumCapacity:)`, which it calls.
            Self.record("__Tree.init(minimumCapacity: Index::Index<Element>.Count)", expected: 4) {
                do {
                    Benchmark.consume(
                        try __Tree<__TreeColumn.Dynamic<Int>>(minimumCapacity: Index<Int>.Count(UInt(4)))
                    )
                } catch {}
            }
        }
    }
#endif
