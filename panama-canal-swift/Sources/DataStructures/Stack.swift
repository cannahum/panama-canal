package struct Stack<T> {
  private var items: [T] = []
  package var count: Int { items.count }

  package init() {}

  package mutating func push(_ item: T) {
    items.append(item)
  }

  package mutating func pop() -> T? {
    // guard !items.isEmpty else { return nil }
    // return items.removeLast()
    // same thing as above:
    return items.popLast()
  }
}
