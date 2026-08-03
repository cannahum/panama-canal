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
  package var children: [Board] = []
  package weak var parent: Board? = nil

  package init(grid: Grid) {
    self.grid = grid
    self.lastMove = nil
  }

  package init(grid: Grid, parent: Board, lastMove: Grid.move) {
    self.grid = grid
    self.parent = parent
    self.lastMove = lastMove
  }

  package func makeMoves() throws {
    for direction in Grid.move.allCases {
      do {
        let childGrid = try grid.moved(direction)
        children.append(Board(grid: childGrid, parent: self, lastMove: direction))
      } catch GridError.invalidMove {
        continue
      }
    }
  }
}

extension Board: CustomStringConvertible {
  package var description: String {
    let header = lastMove.map { "moved \($0)" } ?? " ** initial ** "
    return "\(header)\n\(grid)"
  }
}
