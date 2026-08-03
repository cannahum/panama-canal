// The Swift Programming Language
// https://docs.swift.org/swift-book

import DataStructures
import PanamaCanalCore

@main
struct PanamaCanal {
  static func main() {
    var stdout = StandardOutput()
    print("Welcome to the Panama Canal Puzzle", to: &stdout)
    var q = Queue<Board>()
    var h = HashSet<Board>()
    let start = Board.initialBoard()

    q.enqueue(start)

    var iteration = 0
    while let nextBoard = q.dequeue() {
      iteration += 1
      h.insert(nextBoard)
      if nextBoard.grid.isSolutionBoard() {
        endGameSequence(board: nextBoard, to: &stdout)
        q.printStatistics(to: &stdout)
        h.printStatistics(to: &stdout)
        return
      }
      try! nextBoard.makeMoves()
      for childBoard in nextBoard.children {
        if !h.contains(childBoard) {
          q.enqueue(childBoard)
        }
      }
    }
  }

  static func endGameSequence<Target: TextOutputStream>(board: Board, to output: inout Target) {
    var s = Stack<Board>()
    var curr = board
    s.push(curr)
    while curr.parent != nil {
      s.push(curr.parent!)
      curr = curr.parent!
    }
    var moveCount = 0
    while let nextBoard = s.pop() {
      print("Move \(moveCount)", to: &output)
      print(nextBoard, to: &output)
      moveCount += 1
    }
  }
}
