import PanamaCanalCore
import Testing

// Mirrors panama-canal-zig's grid.zig moveTile* tests. Uses the same
// abstract letters/digits grids Zig used (not the CANAMA/PANAMA puzzle
// data) since these tests are about move mechanics at the four corners,
// not puzzle semantics.
//
// Targets an API that doesn't exist yet:
//   enum Move: CaseIterable { case left, right, up, down }
//   enum GridError: Error { case invalidMove }
//   extension Grid { func moved(_ move: Move) throws -> Grid }

// ---- moved(.left) ----

@Test func movingLeftWithEmptyAtTopLeft() throws {
  let grid = Grid(rows: [[" ", "A", "B", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  let expected = Grid(rows: [["A", " ", "B", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  #expect(try grid.moved(.left) == expected)
}

@Test func movingLeftWithEmptyAtBottomLeft() throws {
  let grid = Grid(rows: [["1", "A", "B", "C", "D", "E"], [" ", "2", "3", "4", "5", "6"]])
  let expected = Grid(rows: [["1", "A", "B", "C", "D", "E"], ["2", " ", "3", "4", "5", "6"]])
  #expect(try grid.moved(.left) == expected)
}

@Test func movingLeftWithEmptyAtTopRightThrows() {
  let grid = Grid(rows: [["1", "A", "B", "C", "D", " "], ["2", "3", "4", "5", "6", "7"]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.left)
  }
}

@Test func movingLeftWithEmptyAtBottomRightThrows() {
  let grid = Grid(rows: [["1", "A", "B", "C", "D", "E"], ["2", "3", "4", "5", "6", " "]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.left)
  }
}

// ---- moved(.right) ----

@Test func movingRightWithEmptyAtTopRight() throws {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", " "], ["1", "2", "3", "4", "5", "6"]])
  let expected = Grid(rows: [["A", "B", "C", "D", " ", "E"], ["1", "2", "3", "4", "5", "6"]])
  #expect(try grid.moved(.right) == expected)
}

@Test func movingRightWithEmptyAtBottomRight() throws {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", "F"], ["1", "2", "3", "4", "5", " "]])
  let expected = Grid(rows: [["A", "B", "C", "D", "E", "F"], ["1", "2", "3", "4", " ", "5"]])
  #expect(try grid.moved(.right) == expected)
}

@Test func movingRightWithEmptyAtTopLeftThrows() {
  let grid = Grid(rows: [[" ", "A", "B", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.right)
  }
}

@Test func movingRightWithEmptyAtBottomLeftThrows() {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", "F"], [" ", "1", "2", "3", "4", "5"]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.right)
  }
}

// ---- moved(.up) ----

@Test func movingUpWithEmptyAtTopLeft() throws {
  let grid = Grid(rows: [[" ", "A", "B", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  let expected = Grid(rows: [["1", "A", "B", "C", "D", "E"], [" ", "2", "3", "4", "5", "6"]])
  #expect(try grid.moved(.up) == expected)
}

@Test func movingUpWithEmptyAtTopRight() throws {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", " "], ["1", "2", "3", "4", "5", "6"]])
  let expected = Grid(rows: [["A", "B", "C", "D", "E", "6"], ["1", "2", "3", "4", "5", " "]])
  #expect(try grid.moved(.up) == expected)
}

@Test func movingUpWithEmptyAtBottomLeftThrows() {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", "F"], [" ", "1", "2", "3", "4", "5"]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.up)
  }
}

@Test func movingUpWithEmptyAtBottomRightThrows() {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", "F"], ["1", "2", "3", "4", "5", " "]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.up)
  }
}

// ---- moved(.down) ----

@Test func movingDownWithEmptyAtBottomLeft() throws {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", "F"], [" ", "1", "2", "3", "4", "5"]])
  let expected = Grid(rows: [[" ", "B", "C", "D", "E", "F"], ["A", "1", "2", "3", "4", "5"]])
  #expect(try grid.moved(.down) == expected)
}

@Test func movingDownWithEmptyAtBottomRight() throws {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", "F"], ["1", "2", "3", "4", "5", " "]])
  let expected = Grid(rows: [["A", "B", "C", "D", "E", " "], ["1", "2", "3", "4", "5", "F"]])
  #expect(try grid.moved(.down) == expected)
}

@Test func movingDownWithEmptyAtTopLeftThrows() {
  let grid = Grid(rows: [[" ", "A", "B", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.down)
  }
}

@Test func movingDownWithEmptyAtTopRightThrows() {
  let grid = Grid(rows: [["A", "B", "C", "D", "E", " "], ["1", "2", "3", "4", "5", "6"]])
  #expect(throws: GridError.invalidMove) {
    try grid.moved(.down)
  }
}
