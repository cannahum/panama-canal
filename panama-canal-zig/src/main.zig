const std = @import("std");
const DataStructures = @import("datastructures");
const GameLib = @import("gamelib");

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();
    try stdout.print("Welcome! We will solve puzzle\n", .{});

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const alloc = gpa.allocator();
    var q = DataStructures.Queue(*GameLib.Board).init(alloc);
    var h = try DataStructures.HashSet(*GameLib.Board, GameLib.hashFn, GameLib.equal).init(alloc, 256);
    const first_board = try GameLib.Board.create(alloc, GameLib.Grid.starting_grid, null, null);

    try q.enqueue(first_board);

    var iteration: u32 = 0;
    // while (q.dequeue()) |next_board| {
    while (q.dequeue()) |next_board| {
        iteration += 1;
        // try stdout.print("iteration: {d}, last move: {any}\n", .{ iteration, next_board.last_move });
        try h.put(next_board);
        if (GameLib.Grid.isTheFinalGrid(next_board.*.grid)) {
            try endGameSequence(next_board, stdout, alloc);
            try q.printStatistics(stdout);
            try h.printStatistics(stdout);
            return;
        }
        try next_board.makeMoves();
        for (next_board.children) |child_board| {
            if (child_board) |cb| {
                if (!h.has(cb)) {
                    // std.debug.print("[main] will enqueue child\n", .{});
                    try q.enqueue(cb);
                    // h.verify();
                }
            }
        }
    } else |_| {}
}

fn endGameSequence(board: *GameLib.Board, writer: anytype, gpa: std.mem.Allocator) !void {
    var s = DataStructures.Stack(*GameLib.Board).init(gpa);
    defer s.deinit();
    var curr = board;
    try s.push(curr);
    while (curr.parent) |prev| {
        try s.push(prev);
        curr = prev;
    }
    var move_count: u8 = 0;
    while (s.pop()) |next_board| {
        try writer.print("Move {d}: ", .{move_count});
        try next_board.print(writer);
        move_count += 1;
    } else |_| {}
}
