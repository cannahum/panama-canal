const std = @import("std");
const Grid = @import("grid.zig");
const Board = @import("board.zig").Board;

// Hash the 12 raw bytes of the grid.
pub fn hashGrid(b: *Board) u64 {
    const g = b.grid;
    return std.hash.Wyhash.hash(0, std.mem.asBytes(&g));
}

pub fn equal(a: *Board, b: *Board) bool {
    return Grid.equal(a.grid, b.grid);
}
