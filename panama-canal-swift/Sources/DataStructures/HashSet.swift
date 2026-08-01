package struct HashSet<T: Hashable> {
  private enum Slot {
    case empty
    case occupied(T)
  }

  private var slots: [Slot]
  private var itemCount: Int = 0
  private var currentCapacityExponent: Int
  private var currentCapacity: Int { 1 << currentCapacityExponent }
  private var numberOfTimesItGrew: Int = 0
  package var count: Int { itemCount }

  package init(_ capacityHint: Int = 3) {
    self.slots = Array(repeating: .empty, count: 1 << capacityHint)
    self.currentCapacityExponent = capacityHint
  }

  package func contains(_ item: T) -> Bool {
    let start = normalizedIndex(for: item)
    for offset in 0..<currentCapacity {
      let i = (start + offset) % currentCapacity
      switch slots[i] {
      case .empty:
        return false
      case .occupied(let existing) where existing == item:
        return true
      default:
        continue
      }
    }
    return false
  }

  package mutating func insert(_ item: T) {
    if itemCount > Int(Double(currentCapacity) * 0.7) {
      rehashSet()
    }
    if place(item) { self.itemCount += 1 }
  }

  private func normalizedIndex(for item: T) -> Int {
    ((item.hashValue % currentCapacity) + currentCapacity) % currentCapacity
  }

  private mutating func rehashSet() {
    let oldSlots = self.slots
    self.currentCapacityExponent += 1
    self.numberOfTimesItGrew += 1
    self.slots = Array(repeating: .empty, count: self.currentCapacity)
    for case .occupied(let item) in oldSlots {
      _ = place(item)
    }
  }

  private mutating func place(_ item: T) -> Bool {
    let start = normalizedIndex(for: item)
    for offset in 0..<currentCapacity {
      let i = (start + offset) % currentCapacity
      switch slots[i] {
      case .empty:
        slots[i] = .occupied(item)
        return true
      case .occupied(let existing) where existing == item:
        // already exists
        return false
      default:
        continue
      }
    }
    return false
  }
}

extension HashSet {
  package func printStatistics<Target: TextOutputStream>(to output: inout Target) {
    print("HashSet Statistics:", to: &output)
    print("Number of times it grew \(numberOfTimesItGrew)", to: &output)
    print("Current size: \(count)", to: &output)
  }
}
