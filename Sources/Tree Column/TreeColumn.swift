public import Tree

/// A tree whose nodes are kept in one column of storage, addressed by generational handles.
public typealias TreeColumn<Element: ~Copyable> = __Tree<__TreeColumn.Dynamic<Element>>
