const std = @import("std");
const DataStructures = @import("datastructures");
const GameLib = @import("gamelib");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var file_writer = std.Io.File.stdout().writer(init.io, &buf);
    const stdout = &file_writer.interface;
    defer stdout.flush() catch {};
    try stdout.print("Welcome! We will solve puzzle\n", .{});

    const alloc = init.gpa;
    // All boards live until the solve ends, so they share one arena. Every child board is
    // created from its parent's allocator, so passing the arena to the first board is enough.
    var board_arena = std.heap.ArenaAllocator.init(alloc);
    defer board_arena.deinit();

    var q = DataStructures.Queue(*GameLib.Board).init(alloc);
    defer q.deinit();
    // var h = try DataStructures.HashSet(*GameLib.Board, GameLib.hashFn, GameLib.equal).init(alloc, 256);
    var h = try DataStructures.HashSetOpen(*GameLib.Board, GameLib.hashFn, GameLib.equal).init(alloc, 8);
    defer h.deinit();
    const first_board = try GameLib.Board.create(board_arena.allocator(), GameLib.Grid.starting_grid, null, null);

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
