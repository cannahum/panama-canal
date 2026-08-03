package final class Board: Hashable {
  package func hash(into hasher: inout Hasher) {
    return grid.hash(into: &hasher)
  }

  package static func == (lhs: Board, rhs: Board) -> Bool {
    return lhs.grid == rhs.grid
  }

  package static func initialBoard() -> Board {
    return Board(grid: Grid.startingGrid)
  }

  package var grid: Grid
  package let lastMove: Grid.move?
  package let from: (row: Int, col: Int)?
  package var children: [Board] = []
  package weak var parent: Board? = nil

  package init(grid: Grid) {
    self.grid = grid
    self.lastMove = nil
  }

  package init(grid: Grid, parent: Board, lastMove: Grid.move, from: (row: Int, col: Int)?) {
    self.grid = grid
    self.parent = parent
    self.lastMove = lastMove
    self.from = from
  }

  package func makeMoves() throws {
    for direction in Grid.move.allCases {
      do {
        let (childGrid, from) = try grid.moved(direction)
        children.append(Board(grid: childGrid, parent: self, lastMove: direction, from: from))
      } catch GridError.invalidMove {
        continue
      }
    }
  }
}

extension Board: CustomStringConvertible {
  package var description: String {
    let header = lastMove.map { "moved \($0)" } ?? " ** initial ** "

    guard let move = lastMove, let a = try? grid.findCoordinatesOfEmpty() else {
      return "\(header)\n\(grid)"
    }

    let b: (row: Int, col: Int)
    switch move {
    case .left: b = (row: a.row, col: a.col - 1)
    case .right: b = (row: a.row, col: a.col + 1)
    case .up: b = (row: a.row - 1, col: a.col)
    case .down: b = (row: a.row + 1, col: a.col)
    }

    return "\(header)\n\(grid.described(highlighting: [a, b]))"
  }
}
