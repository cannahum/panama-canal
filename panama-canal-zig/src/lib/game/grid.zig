const std = @import("std");

pub const GridError = error{ InvalidMove, IllegalBoard };

pub const ET: u8 = ' '; // Empty Tile

pub const GridType = [2][6]u8;

pub fn equal(a: GridType, b: GridType) bool {
    for (a, b) |rowA, rowB| {
        for (rowA, rowB) |charA, charB| {
            if (charA != charB) return false;
        }
    }
    return true;
}

pub const starting_grid: GridType = .{
    .{ 'C', 'A', 'N', 'A', 'M', 'A' },
    .{ 'P', 'A', 'N', 'A', 'L', ET },
};

pub const final_grid: GridType = .{
    .{ 'P', 'A', 'N', 'A', 'M', 'A' },
    .{ 'C', 'A', 'N', 'A', 'L', ET },
};

pub fn isTheFinalGrid(grid: GridType) bool {
    return equal(grid, final_grid);
}

const CoorType = [2]u4;

pub fn findCoordinatesOfEmpty(g: GridType) GridError!CoorType {
    for (g, 0..) |row, rowIndex| {
        for (row, 0..) |char, colIndex| {
            if (char == ET) return .{ @intCast(rowIndex), @intCast(colIndex) };
        }
    }
    return GridError.IllegalBoard;
}

pub fn emptyIsInTheLastColumn(coor: CoorType) bool {
    return coor[1] == 5;
}

pub fn emptyIsInFirstColumn(coor: CoorType) bool {
    return coor[1] == 0;
}

pub fn emptyIsInTopRow(coor: CoorType) bool {
    return coor[0] == 0;
}

pub fn emptyIsInBottomRow(coor: CoorType) bool {
    return coor[0] == 1;
}

pub const GridMove = enum {
    MoveLeft,
    MoveDown,
    MoveUp,
    MoveRight,
};

pub fn moveTile(g: *const GridType, direction: GridMove) GridError!GridType {
    switch (direction) {
        GridMove.MoveLeft => return moveTileLeft(g),
        GridMove.MoveDown => return moveTileDown(g),
        GridMove.MoveUp => return moveTileUp(g),
        GridMove.MoveRight => return moveTileRight(g),
    }
}

fn moveTileLeft(g: *const GridType) GridError!GridType {
    var clonedGrid = g.*;
    const emptyCoor = try findCoordinatesOfEmpty(clonedGrid);
    if (emptyIsInTheLastColumn(emptyCoor)) {
        return GridError.InvalidMove;
    }
    clonedGrid[emptyCoor[0]][emptyCoor[1]] = clonedGrid[emptyCoor[0]][emptyCoor[1] + 1];
    clonedGrid[emptyCoor[0]][emptyCoor[1] + 1] = ET;
    return clonedGrid;
}

fn moveTileRight(g: *const GridType) GridError!GridType {
    var clonedGrid = g.*;
    const emptyCoor = try findCoordinatesOfEmpty(clonedGrid);
    if (emptyIsInFirstColumn(emptyCoor)) {
        return GridError.InvalidMove;
    }
    clonedGrid[emptyCoor[0]][emptyCoor[1]] = clonedGrid[emptyCoor[0]][emptyCoor[1] - 1];
    clonedGrid[emptyCoor[0]][emptyCoor[1] - 1] = ET;
    return clonedGrid;
}

fn moveTileUp(g: *const GridType) GridError!GridType {
    var clonedGrid = g.*;
    const emptyCoor = try findCoordinatesOfEmpty(clonedGrid);
    if (emptyIsInBottomRow(emptyCoor)) {
        return GridError.InvalidMove;
    }
    clonedGrid[emptyCoor[0]][emptyCoor[1]] = clonedGrid[emptyCoor[0] + 1][emptyCoor[1]];
    clonedGrid[emptyCoor[0] + 1][emptyCoor[1]] = ET;
    return clonedGrid;
}

fn moveTileDown(g: *const GridType) GridError!GridType {
    var clonedGrid = g.*;
    const emptyCoor = try findCoordinatesOfEmpty(clonedGrid);
    if (emptyIsInTopRow(emptyCoor)) {
        return GridError.InvalidMove;
    }
    clonedGrid[emptyCoor[0]][emptyCoor[1]] = clonedGrid[emptyCoor[0] - 1][emptyCoor[1]];
    clonedGrid[emptyCoor[0] - 1][emptyCoor[1]] = ET;
    return clonedGrid;
}

pub const Highlight = struct {
    a_row: usize,
    a_col: usize, // the empty tile (after the move)
    b_row: usize,
    b_col: usize, // the tile that swapped with it
};

/// Prints the grid as two lines. Empty tile (ET) shows as '.'.
/// If `highlight` is set, those two cells are shown as `[X]`.
pub fn print(g: *const GridType, writer: anytype, highlight: ?Highlight) !void {
    for (g.*, 0..) |row, r| {
        for (row, 0..) |ch_raw, c| {
            const ch: u8 = if (ch_raw == ET) '.' else ch_raw;

            const hi = highlight;
            const is_a = hi != null and hi.?.a_row == r and hi.?.a_col == c;
            const is_b = hi != null and hi.?.b_row == r and hi.?.b_col == c;

            if (is_a or is_b) {
                try writer.print("[{c}]", .{ch});
            } else {
                // pad with spaces for readability
                try writer.print(" {c} ", .{ch});
            }
        }
        try writer.writeByte('\n');
    }
}

// Test equal function
test "equal returns false for different grids" {
    const grid1 = starting_grid;
    const grid2 = final_grid;
    const result = equal(grid1, grid2);
    std.debug.assert(result == false);
}

// Test isTheFinalGrid function
test "isTheFinalGrid returns true for final_grid" {
    const grid1 = final_grid;
    const result = isTheFinalGrid(grid1);
    std.debug.assert(result == true);
}

test "isTheFinalGrid returns false for non-final_grid" {
    const grid1 = starting_grid;
    const result = isTheFinalGrid(grid1);
    std.debug.assert(result == false);
}

test "equal returns true for identical grids" {
    const grid1 = starting_grid;
    const grid2 = starting_grid;
    const result = equal(grid1, grid2);
    std.debug.assert(result == true);
}

// Test moveTileLeft scenarios
test "moveTileLeft with empty at top left" {
    var grid: GridType = .{ .{ ET, 'A', 'B', 'C', 'D', 'E' }, .{ '1', '2', '3', '4', '5', '6' } };
    const expected: GridType = .{ .{ 'A', ET, 'B', 'C', 'D', 'E' }, .{ '1', '2', '3', '4', '5', '6' } };
    const result = try moveTileLeft(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileLeft with empty at bottom left" {
    var grid: GridType = .{ .{ '1', 'A', 'B', 'C', 'D', 'E' }, .{ ET, '2', '3', '4', '5', '6' } };
    const expected: GridType = .{ .{ '1', 'A', 'B', 'C', 'D', 'E' }, .{ '2', ET, '3', '4', '5', '6' } };
    const result = try moveTileLeft(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileLeft with empty at top right" {
    var grid: GridType = .{
        .{ '1', 'A', 'B', 'C', 'D', ET },
        .{ '2', '3', '4', '5', '6', '7' },
    };
    const res = moveTileLeft(&grid);
    if (res) |_| {
        return error.TestExpectedError; // we expected an error
    } else |err| {
        try std.testing.expectEqual(GridError.InvalidMove, err);
    }
}

test "moveTileLeft with empty at bottom right" {
    var grid: GridType = .{
        .{ '1', 'A', 'B', 'C', 'D', 'E' },
        .{ '2', '3', '4', '5', '6', ET },
    };
    const res = moveTileLeft(&grid);
    if (res) |_| {
        return error.TestExpectedError; // we expected an error
    } else |err| {
        try std.testing.expectEqual(GridError.InvalidMove, err);
    }
}
// ---- moveTileRight ----
test "moveTileRight with empty at top right" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', ET }, .{ '1', '2', '3', '4', '5', '6' } };
    const expected: GridType = .{ .{ 'A', 'B', 'C', 'D', ET, 'E' }, .{ '1', '2', '3', '4', '5', '6' } };
    const result = try moveTileRight(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileRight with empty at bottom right" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ '1', '2', '3', '4', '5', ET } };
    const expected: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ '1', '2', '3', '4', ET, '5' } };
    const result = try moveTileRight(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileRight with empty at top left" {
    var grid: GridType = .{ .{ ET, 'A', 'B', 'C', 'D', 'E' }, .{ '1', '2', '3', '4', '5', '6' } };
    const res = moveTileRight(&grid);
    if (res) |_| return error.TestExpectedError else |err| try std.testing.expectEqual(GridError.InvalidMove, err);
}

test "moveTileRight with empty at bottom left" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ ET, '1', '2', '3', '4', '5' } };
    const res = moveTileRight(&grid);
    if (res) |_| return error.TestExpectedError else |err| try std.testing.expectEqual(GridError.InvalidMove, err);
}

// ---- moveTileUp ----
test "moveTileUp with empty at top left" {
    var grid: GridType = .{ .{ ET, 'A', 'B', 'C', 'D', 'E' }, .{ '1', '2', '3', '4', '5', '6' } };
    const expected: GridType = .{ .{ '1', 'A', 'B', 'C', 'D', 'E' }, .{ ET, '2', '3', '4', '5', '6' } };
    const result = try moveTileUp(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileUp with empty at top right" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', ET }, .{ '1', '2', '3', '4', '5', '6' } };
    const expected: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', '6' }, .{ '1', '2', '3', '4', '5', ET } };
    const result = try moveTileUp(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileUp with empty at bottom left" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ ET, '1', '2', '3', '4', '5' } };
    const res = moveTileUp(&grid);
    if (res) |_| return error.TestExpectedError else |err| try std.testing.expectEqual(GridError.InvalidMove, err);
}

test "moveTileUp with empty at bottom right" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ '1', '2', '3', '4', '5', ET } };
    const res = moveTileUp(&grid);
    if (res) |_| return error.TestExpectedError else |err| try std.testing.expectEqual(GridError.InvalidMove, err);
}

// ---- moveTileDown ----
test "moveTileDown with empty at bottom left" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ ET, '1', '2', '3', '4', '5' } };
    const expected: GridType = .{ .{ ET, 'B', 'C', 'D', 'E', 'F' }, .{ 'A', '1', '2', '3', '4', '5' } };
    const result = try moveTileDown(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileDown with empty at bottom right" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', 'F' }, .{ '1', '2', '3', '4', '5', ET } };
    const expected: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', ET }, .{ '1', '2', '3', '4', '5', 'F' } };
    const result = try moveTileDown(&grid);
    try std.testing.expectEqual(expected, result);
}

test "moveTileDown with empty at top left" {
    var grid: GridType = .{ .{ ET, 'A', 'B', 'C', 'D', 'E' }, .{ '1', '2', '3', '4', '5', '6' } };
    const res = moveTileDown(&grid);
    if (res) |_| return error.TestExpectedError else |err| try std.testing.expectEqual(GridError.InvalidMove, err);
}

test "moveTileDown with empty at top right" {
    var grid: GridType = .{ .{ 'A', 'B', 'C', 'D', 'E', ET }, .{ '1', '2', '3', '4', '5', '6' } };
    const res = moveTileDown(&grid);
    if (res) |_| return error.TestExpectedError else |err| try std.testing.expectEqual(GridError.InvalidMove, err);
}
