const std = @import("std");
const Grid = @import("grid.zig");
const Stack = @import("datastructures").Stack;

pub const Board = struct {
    gpa: std.mem.Allocator,
    parent: ?*Board,
    children: [3]?*Board,
    last_move: ?Grid.GridMove,
    grid: Grid.GridType,

    pub fn create(gpa: std.mem.Allocator, initial: Grid.GridType, parent: ?*Board, last_move: ?Grid.GridMove) !*Board {
        const b = try gpa.create(Board);
        errdefer gpa.destroy(b);
        b.* = .{
            .gpa = gpa,
            .grid = initial,
            .parent = parent,
            .last_move = last_move,
            .children = .{ null, null, null },
        };
        return b;
    }

    pub fn destroyTree(self: *Board) void {
        var stack = Stack(*Board).init(self.gpa);
        defer stack.deinit();

        stack.push(self) catch unreachable;
        while (stack.pop()) |b| {
            inline for (0..b.children.len) |i| {
                if (b.children[i]) |child| {
                    stack.push(child) catch unreachable;
                    b.children[i] = null;
                }
            }
            b.parent = null;
            b.last_move = null;
            b.gpa.destroy(b);
        } else |_| {}
    }

    pub fn attachChild(self: *Board, child: *Board) !void {
        for (&self.children) |*slot| {
            if (slot.* == null) {
                slot.* = child;
                return;
            }
        }
        return error.NoChildSlot;
    }

    pub fn makeMoves(self: *Board) !void {
        for (std.meta.tags(Grid.GridMove)) |field| {
            const g = self.grid;
            const childGrid = Grid.moveTile(&g, field) catch |e| {
                switch (e) {
                    Grid.GridError.InvalidMove => continue,
                    else => return e,
                }
            };
            const childBoard = try Board.create(self.gpa, childGrid, self, field);
            try self.attachChild(childBoard);
        }
    }

    /// First line: direction or `*initial*`.
    /// Then the grid, highlighting the empty and the tile that moved.
    pub fn print(self: *const Board, writer: anytype) !void {
        if (self.last_move) |mv| {
            try writer.print("{s}\n", .{moveName(mv)});
        } else {
            try writer.writeAll("*initial*\n");
        }

        // Compute highlights from the current grid + last_move (if any).
        var hi: ?Grid.Highlight = null;
        if (self.last_move) |mv| {
            const coor = try Grid.findCoordinatesOfEmpty(self.grid); // [2]u4
            const er: usize = @intCast(coor[0]);
            const ec: usize = @intCast(coor[1]);

            var br = er;
            var bc = ec;
            switch (mv) {
                // After MoveLeft, empty is now to the RIGHT of the moved tile
                .MoveLeft => bc = ec - 1,
                // After MoveRight, empty is now to the LEFT of the moved tile
                .MoveRight => bc = ec + 1,
                // After MoveUp, empty is now BELOW the moved tile
                .MoveUp => br = er - 1,
                // After MoveDown, empty is now ABOVE the moved tile
                .MoveDown => br = er + 1,
            }
            hi = .{ .a_row = er, .a_col = ec, .b_row = br, .b_col = bc };
        }

        try Grid.print(&self.grid, writer, hi);
    }
};

fn moveName(m: Grid.GridMove) []const u8 {
    return switch (m) {
        .MoveLeft => "left",
        .MoveRight => "right",
        .MoveUp => "up",
        .MoveDown => "down",
    };
}

test "simple board creation and destruction" {
    const a = std.testing.allocator;

    const start: Grid.GridType = .{
        .{ Grid.ET, 'A', 'B', 'C', 'D', 'E' },
        .{ '1', '2', '3', '4', '5', '6' },
    };

    const root = try Board.create(a, start, null, null);
    try root.makeMoves();
    var numberOfBoards: u4 = 0;
    for (root.children) |child| {
        if (child != null) {
            try std.testing.expectEqual(root, child.?.parent);
            numberOfBoards += 1;
        }
    }
    try std.testing.expectEqual(2, numberOfBoards);
    root.destroyTree();
    try std.testing.expect(true);
}
