pub const Grid = @import("grid.zig");
pub const Board = @import("board.zig").Board;

const utils = @import("utils.zig");

pub const hashFn = utils.hashGrid;
pub const equal = utils.equal;
