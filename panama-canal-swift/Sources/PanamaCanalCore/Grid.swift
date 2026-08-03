package struct Grid: Hashable, Equatable {
  var rows: [[Character]]

  package static let startingGrid = Grid(rows: [
    ["C", "A", "N", "A", "M", "A"],
    ["P", "A", "N", "A", "L", " "],
  ])

  private static let solutionGrid = Grid(rows: [
    ["P", "A", "N", "A", "M", "A"],
    ["C", "A", "N", "A", "L", " "],
  ])

  package init(rows: [[Character]]) {
    self.rows = rows
  }

  package func isSolutionBoard() -> Bool {
    return self == Grid.solutionGrid
  }

  package enum move: CaseIterable {
    case left, right, up, down
  }

  package func moved(_ direction: move) throws -> Grid {
    switch direction {
    case .left:
      return try moveLeft()
    case .down:
      return try moveDown()
    case .right:
      return try moveRight()
    case .up:
      return try moveUp()
    }
  }

  package func findCoordinatesOfEmpty() throws -> (row: Int, col: Int) {
    for rowIndex in 0..<rows.count {
      for colIndex in 0..<rows[rowIndex].count {
        let char = rows[rowIndex][colIndex]
        if char == " " {
          return (row: rowIndex, col: colIndex)
        }
      }
    }
    throw GridError.emptyTileNotFound
  }

  private func moveLeft() throws -> Grid {
    let emptyCoordinates = try findCoordinatesOfEmpty()
    if try emptyIsInLastColumn(emptyCoordinates) { throw GridError.invalidMove }
    var clonedGrid = Grid(rows: self.rows)
    clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col] =
      clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col + 1]
    clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col + 1] = " "
    return clonedGrid
  }

  private func moveRight() throws -> Grid {
    let emptyCoordinates = try findCoordinatesOfEmpty()
    if try emptyIsInFirstColumn(emptyCoordinates) { throw GridError.invalidMove }
    var clonedGrid = Grid(rows: self.rows)
    clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col] =
      clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col - 1]
    clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col - 1] = " "
    return clonedGrid
  }

  private func moveUp() throws -> Grid {
    let emptyCoordinates = try findCoordinatesOfEmpty()
    if try emptyIsInLastRow(emptyCoordinates) { throw GridError.invalidMove }
    var clonedGrid = Grid(rows: self.rows)
    clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col] =
      clonedGrid.rows[emptyCoordinates.row + 1][emptyCoordinates.col]
    clonedGrid.rows[emptyCoordinates.row + 1][emptyCoordinates.col] = " "
    return clonedGrid
  }

  private func moveDown() throws -> Grid {
    let emptyCoordinates = try findCoordinatesOfEmpty()
    if try emptyIsInFirstRow(emptyCoordinates) { throw GridError.invalidMove }
    var clonedGrid = Grid(rows: self.rows)
    clonedGrid.rows[emptyCoordinates.row][emptyCoordinates.col] =
      clonedGrid.rows[emptyCoordinates.row - 1][emptyCoordinates.col]
    clonedGrid.rows[emptyCoordinates.row - 1][emptyCoordinates.col] = " "
    return clonedGrid
  }

  private func emptyIsInFirstColumn(_ emptyCoordinates: (row: Int, col: Int)) throws -> Bool {
    return emptyCoordinates.col == 0
  }

  private func emptyIsInLastColumn(_ emptyCoordinates: (row: Int, col: Int)) throws -> Bool {
    return emptyCoordinates.col == rows[0].count - 1
  }

  private func emptyIsInFirstRow(_ emptyCoordinates: (row: Int, col: Int)) throws -> Bool {
    return emptyCoordinates.row == 0
  }

  private func emptyIsInLastRow(_ emptyCoordinates: (row: Int, col: Int)) throws -> Bool {
    return emptyCoordinates.row == rows.count - 1
  }
}

extension Grid: CustomStringConvertible {
  package func described(highlighting: [(row: Int, col: Int)] = []) -> String {
    var lines: [String] = []
    for (r, row) in rows.enumerated() {
      var line = ""
      for (c, char) in row.enumerated() {
        let isHighlighted = highlighting.contains { $0.row == r && $0.col == c }
        if isHighlighted {
          if char == " " {
            line += "[.]"
          } else {
            line += "[\(char)]"
          }
        } else {
          line += " \(char) "
        }
      }
      lines.append(line)
    }
    return lines.joined(separator: "\n")
  }

  package var description: String {
    described()
  }
}
