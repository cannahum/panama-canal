import PanamaCanalCore
import Testing

// Mirrors and expands on panama-canal-zig's board.zig, whose one test covers
// creation, makeMoves() child count, and parent back-pointers. Swift's ARC
// removes the need for anything like destroyTree(), but that's exactly why
// it's worth separately proving the weak-parent design from earlier doesn't
// leak (see boardTreeDeallocatesWhenRootIsDropped below).
//
// Board.initialBoard() is the only public way to get a "real" root board
// (always Grid.startingGrid); Board(grid:) is used below only where a test
// needs an arbitrary, non-puzzle grid to exercise makeMoves() mechanics at a
// specific board shape (corners vs. a middle column).

@Test func initialBoardUsesTheRealStartingGridWithNoParentOrLastMove() {
  let root = Board.initialBoard()
  #expect(root.grid == Grid.startingGrid)
  #expect(root.parent == nil)
  #expect(root.lastMove == nil)
}

@Test func childBoardTracksParentByIdentity() throws {
  let root = Board.initialBoard()
  // Grid.startingGrid's empty tile is at the bottom-right corner (last row,
  // last column), so only .right and .down are actually legal moves here.
  let childGrid = try Grid.startingGrid.moved(.right)
  let child = Board(grid: childGrid, parent: root, lastMove: .right)

  // Board is a class (reference type) with no Equatable conformance of its
  // own, so identity (===) is the right check here, not ==.
  #expect(child.parent === root)
  #expect(child.lastMove == .right)
}

@Test func makeMovesFromACornerGeneratesExactlyTwoChildren() throws {
  // Empty at top-left (row 0, col 0): moveLeft and moveUp are valid;
  // moveRight and moveDown are not. Same starting position Zig's own board
  // test used.
  let grid = Grid(rows: [[" ", "A", "B", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  let root = Board(grid: grid)
  try root.makeMoves()
  #expect(root.children.count == 2)
}

@Test func makeMovesFromAMiddleColumnGeneratesExactlyThreeChildren() throws {
  // Empty at a middle column (not first/last column, so both moveLeft and
  // moveRight are valid) means up to 3 total valid moves: left, right, and
  // exactly one of up/down (a 2-row grid can never have both up and down
  // valid at once, since a position is always in exactly one of the two
  // rows). 3 is the maximum possible for this puzzle's shape.
  let grid = Grid(rows: [["A", "B", " ", "C", "D", "E"], ["1", "2", "3", "4", "5", "6"]])
  let root = Board(grid: grid)
  try root.makeMoves()
  #expect(root.children.count == 3)
}

@Test func makeMovesChildrenHaveCorrectParentAndGrid() throws {
  let root = Board.initialBoard()
  try root.makeMoves()
  for child in root.children {
    #expect(child.parent === root)
    let move = try #require(child.lastMove)
    #expect(child.grid == (try Grid.startingGrid.moved(move)))
  }
}

@Test func boardTreeDeallocatesWhenRootIsDropped() throws {
  weak var probe: Board?
  do {
    var root: Board? = Board.initialBoard()
    try root!.makeMoves()
    probe = root!.children.first
    #expect(probe != nil)
    root = nil  // drop the only strong reference to the whole tree
  }
  // If parent were a strong reference instead of weak, this tree would
  // leak: each child's strong `parent` back-link would keep the root (and
  // therefore every sibling) alive forever, even with `root` gone.
  #expect(probe == nil)
}
