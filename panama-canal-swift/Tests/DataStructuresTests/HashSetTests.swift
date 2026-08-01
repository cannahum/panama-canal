import DataStructures
import Testing

// Deliberately weak hash: only `x` contributes, so any two values sharing
// the same `x` collide into the same bucket even though they aren't equal
// (equality is still auto-synthesized from x, y, AND z). That's exactly the
// scenario probing has to handle: same bucket, not equal, keep looking.
struct Coordinates: Hashable {
  let x: Int
  let y: Int
  let z: Int

  func hash(into hasher: inout Hasher) {
    hasher.combine(x)
  }
}

@Test func containsIsFalseOnEmptySet() {
  let hs = HashSet<Coordinates>()
  #expect(!hs.contains(Coordinates(x: 0, y: 0, z: 0)))
}

@Test func containsFindsInsertedValues() {
  var hs = HashSet<Coordinates>()
  let origin = Coordinates(x: 0, y: 0, z: 0)
  let random = Coordinates(x: 10, y: -20, z: 0)
  hs.insert(origin)
  hs.insert(random)
  #expect(hs.contains(Coordinates(x: 0, y: 0, z: 0)))
  #expect(hs.contains(Coordinates(x: 10, y: -20, z: 0)))
  #expect(!hs.contains(Coordinates(x: 0, y: -10, z: 20)))
}

@Test func duplicateInsertDoesNotIncreaseCount() {
  var hs = HashSet<Coordinates>()
  let point = Coordinates(x: 1, y: 2, z: 3)
  hs.insert(point)
  hs.insert(point)
  hs.insert(point)
  #expect(hs.count == 1)
}

@Test func collidingValuesAreBothFindable() {
  // Same x -> same hash -> same starting bucket -> forces probing.
  var hs = HashSet<Coordinates>()
  let a = Coordinates(x: 5, y: 0, z: 0)
  let b = Coordinates(x: 5, y: 1, z: 0)
  let c = Coordinates(x: 5, y: 2, z: 0)
  hs.insert(a)
  hs.insert(b)
  hs.insert(c)

  #expect(hs.contains(a))
  #expect(hs.contains(b))
  #expect(hs.contains(c))
  #expect(hs.count == 3)
  // Same bucket as a/b/c, but a genuinely different value that was never inserted.
  #expect(!hs.contains(Coordinates(x: 5, y: 99, z: 99)))
}

@Test func growthPreservesAllInsertedValues() {
  var hs = HashSet<Coordinates>()
  let items = (0..<50).map { Coordinates(x: $0, y: 0, z: 0) }
  for item in items {
    hs.insert(item)
  }
  #expect(hs.count == 50)
  for item in items {
    #expect(hs.contains(item))
  }
}
