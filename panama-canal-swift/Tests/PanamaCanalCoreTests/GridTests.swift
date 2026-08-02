import PanamaCanalCore
import Testing

@Test func identicalGridsAreEqual() {
  let a = Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", " "]])
  let b = Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", " "]])
  #expect(a == b)
}

@Test func differentGridsAreNotEqual() {
  let a = Grid.startingGrid
  let b = Grid(rows: [["P", "A", "N", "A", "M", "A"], ["C", "A", "N", "A", "L", " "]])
  #expect(a != b)
}

@Test func gridsDifferingByOneCharacterAreNotEqual() {
  let a = Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", " "]])
  let b = Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", "X"]])
  #expect(a != b)
}

@Test func equalGridsShareTheSameHash() {
  let a = Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", " "]])
  let b = Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", " "]])
  #expect(a.hashValue == b.hashValue)
}

@Test func gridWorksAsSetElement() {
  var visited = Set<Grid>()
  visited.insert(Grid.startingGrid)
  #expect(visited.contains(Grid(rows: [["C", "A", "N", "A", "M", "A"], ["P", "A", "N", "A", "L", " "]])))
}

@Test func startingGridIsNotTheSolution() {
  #expect(!Grid.startingGrid.isSolutionBoard())
}

@Test func solutionGridIsRecognizedAsTheSolution() {
  let solved = Grid(rows: [["P", "A", "N", "A", "M", "A"], ["C", "A", "N", "A", "L", " "]])
  #expect(solved.isSolutionBoard())
}
