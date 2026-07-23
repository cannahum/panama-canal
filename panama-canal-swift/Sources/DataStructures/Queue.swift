package struct Queue<T> {
  private final class Node {
    let value: T
    var next: Node?

    init(_ value: T, next: Node? = nil) {
      self.value = value
      self.next = next
    }
  }

  package init() {}
  private var head: Node?
  private var tail: Node?
  private var maxSeen: Int = 0
  private var len: Int = 0
  package var count: Int { self.len }

  package mutating func enqueue(_ item: T) {
    let n = Node(item)
    if let t = self.tail {
      t.next = n
    } else {
      self.head = n
    }
    self.tail = n
    self.len += 1
    if self.len > self.maxSeen {
      self.maxSeen = self.len
    }
  }

  package mutating func dequeue() -> T? {
    guard let head else { return nil }
    let next = head.next
    let data = head.value
    self.head = next
    if self.head == nil {
      // became empty: clear tail too
      self.tail = nil
    }
    self.len -= 1
    return data
  }
}

extension Queue {
  package func printStatistics<Target: TextOutputStream>(to output: inout Target) {
    print("Queue Statistics:", to: &output)
    print("Current size: \(len)", to: &output)
    print("Max size (high-water mark): \(maxSeen)", to: &output)
  }
}
