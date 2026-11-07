const std = @import("std");
const DataStructureErrors = @import("errors.zig").DataStructureErrors;
const HashUtils = @import("hash_equality_utils.zig");

pub fn HashSetOpen(
    comptime Item: type,
    comptime hashFn: fn (Item) u64,
    comptime equalFn: fn (Item, Item) bool,
) type {
    const Slot = union(enum) {
        empty,
        tombstone,
        occupied: Item,
    };

    return struct {
        const Self = @This();

        gpa: std.mem.Allocator,
        slots: []Slot,
        current_capacity_exponent: u6,
        stats_number_of_times_it_grew: usize,
        stats_number_of_items: usize,
        stats_number_of_tombstones: usize,

        pub fn init(gpa: std.mem.Allocator, capacity_hint: u6) !Self {
            const current_capacity = @as(usize, 1) << capacity_hint;
            const slots = try gpa.alloc(Slot, current_capacity);
            @memset(slots, .empty);

            return .{
                .gpa = gpa,
                .slots = slots,
                .current_capacity_exponent = capacity_hint,
                .stats_number_of_times_it_grew = 0,
                .stats_number_of_items = 0,
                .stats_number_of_tombstones = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            self.gpa.free(self.slots);
            self.* = undefined;
        }

        pub fn size(self: *const Self) usize {
            return self.stats_number_of_items;
        }

        pub fn has(self: *const Self, item: Item) bool {
            const current_cap = self.currentCapacity();
            const start = self.normalizedIndex(item);
            for (0..current_cap) |offset| {
                const i = (start + offset) & (current_cap - 1);
                switch (self.slots[i]) {
                    .occupied => |existing| if (equalFn(existing, item)) return true,
                    .tombstone => {},
                    .empty => return false,
                }
            }
            return false;
        }

        pub fn put(self: *Self, item: Item) !void {
            if ((self.stats_number_of_items + self.stats_number_of_tombstones) * 10 > self.currentCapacity() * 7) {
                try self.rehashSet();
            }
            if (self.place(item)) {
                self.stats_number_of_items += 1;
            }
        }

        pub fn remove(self: *Self, item: Item) DataStructureErrors!void {
            const current_cap = self.currentCapacity();
            const start = self.normalizedIndex(item);
            for (0..current_cap) |offset| {
                const i = (start + offset) & (current_cap - 1);
                switch (self.slots[i]) {
                    .occupied => |existing| if (equalFn(existing, item)) {
                        self.slots[i] = .tombstone;
                        self.stats_number_of_items -= 1;
                        self.stats_number_of_tombstones += 1;
                        return;
                    },
                    .empty => return DataStructureErrors.ItemNotFound,
                    .tombstone => {},
                }
            }
            return DataStructureErrors.ItemNotFound;
        }

        pub fn printStatistics(self: *Self, writer: anytype) !void {
            try writer.print("HashSetOpen Statistics:\n", .{});
            try writer.print("Total items: {}\n", .{self.stats_number_of_items});
            try writer.print("Number of tombstones: {}\n", .{self.stats_number_of_tombstones});
            try writer.print("Number of times it grew: {}\n", .{self.stats_number_of_times_it_grew});
        }

        fn normalizedIndex(self: *const Self, item: Item) usize {
            const current_cap = self.currentCapacity();
            return @intCast(hashFn(item) & (current_cap - 1));
        }

        fn place(self: *Self, item: Item) bool {
            const start = self.normalizedIndex(item);
            const current_cap = self.currentCapacity();
            var first_tombstone: ?usize = null;
            for (0..current_cap) |offset| {
                const i = (start + offset) & (current_cap - 1);
                switch (self.slots[i]) {
                    .occupied => |existing| if (equalFn(existing, item)) return false,
                    .tombstone => if (first_tombstone == null) {
                        first_tombstone = i;
                    },
                    .empty => {
                        if (first_tombstone) |t| {
                            self.slots[t] = .{ .occupied = item };
                            self.stats_number_of_tombstones -= 1;
                        } else {
                            self.slots[i] = .{ .occupied = item };
                        }
                        return true;
                    },
                }
            }
            if (first_tombstone) |t| {
                self.slots[t] = .{ .occupied = item };
                self.stats_number_of_tombstones -= 1;
                return true;
            }
            return false;
        }

        fn rehashSet(self: *Self) !void {
            const old_slots = self.slots;

            // only grow the array if "real" (not tombstone) items have grown enough.
            const needs_growth = self.stats_number_of_items * 10 > self.currentCapacity() * 7 / 2;
            const new_exp = if (needs_growth) self.current_capacity_exponent + 1 else self.current_capacity_exponent;
            const slots = try self.gpa.alloc(Slot, @as(usize, 1) << new_exp);
            @memset(slots, .empty);

            self.current_capacity_exponent = new_exp;
            self.slots = slots;
            defer self.gpa.free(old_slots);
            for (old_slots) |slot| {
                switch (slot) {
                    .occupied => |item| _ = self.place(item),
                    .empty => {},
                    .tombstone => {},
                }
            }
            if (needs_growth) self.stats_number_of_times_it_grew += 1;
            self.stats_number_of_tombstones = 0;
        }

        fn currentCapacity(self: *const Self) usize {
            return @as(usize, 1) << self.current_capacity_exponent;
        }
    };
}

// --------------------------------------------

test "HashSetOpen<int>: init/deinit (no leaks)" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.hashI32, HashUtils.eqlI32).init(a, 0);
    defer set.deinit();

    try std.testing.expectEqual(0, set.size());
    try std.testing.expect(!set.has(123));
}

test "HashSetOpen<int>: put/has/remove happy path" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.hashI32, HashUtils.eqlI32).init(a, 8);
    defer set.deinit();

    try set.put(10);
    try set.put(20);
    try set.put(30);

    try std.testing.expect(set.has(10));
    try std.testing.expect(set.has(20));
    try std.testing.expect(set.has(30));
    try std.testing.expectEqual(3, set.size());

    try set.remove(20);
    try std.testing.expect(!set.has(20));
    try std.testing.expectEqual(2, set.size());

    // removing again should be an error.
    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(20));
    try std.testing.expectEqual(2, set.size());
}

test "HashSetOpen<int>: duplicate inserts don't increase size" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.hashI32, HashUtils.eqlI32).init(a, 8);
    defer set.deinit();

    try set.put(42);
    try set.put(42);
    try set.put(42);

    try std.testing.expect(set.has(42));
    try std.testing.expectEqual(1, set.size());
}

test "HashSetOpen<int>: remove on empty / not found returns ItemNotFound error" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.hashI32, HashUtils.eqlI32).init(a, 8);
    defer set.deinit();

    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(999));
    try set.put(1);
    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(2));
}

test "HashSetOpen<int>: re-insert after remove in a collision chain" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.badHashI32, HashUtils.eqlI32).init(a, 3);
    defer set.deinit();

    try set.put(1); // slot 0
    try set.put(2); // slot 1 (collides)
    try set.remove(1);
    try set.put(2); // must NOT create a second 2
    try std.testing.expectEqual(1, set.size());
    try set.remove(2);
    try std.testing.expect(!set.has(2)); // no leftover duplicate
}

test "HashSetOpen<int>: put/remove churn doesn't blow up capacity" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.hashI32, HashUtils.eqlI32).init(a, 3);
    defer set.deinit();

    var i: i32 = 0;
    while (i < 1000) : (i += 1) {
        try set.put(i);
        try set.remove(i);
    }
    try std.testing.expectEqual(0, set.size());
    try std.testing.expect(set.currentCapacity() <= 16);
}

test "HashSetOpen<int>: heavy collisions via bad hash" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.badHashI32, HashUtils.eqlI32).init(a, 8);
    defer set.deinit();

    // All items collide into the same slot; exercises chaining & remove
    const N = 200;
    var i: i32 = 0;
    while (i < N) : (i += 1) {
        try set.put(i);
    }
    try std.testing.expectEqual(N, set.size());

    // Spot check membership
    try std.testing.expect(set.has(0));
    try std.testing.expect(set.has(57));
    try std.testing.expect(set.has(199));

    // Remove a few from the middle / edges
    try set.remove(0);
    try set.remove(57);
    try set.remove(199);
    try std.testing.expectEqual(N - 3, set.size());

    try std.testing.expect(!set.has(0));
    try std.testing.expect(!set.has(57));
    try std.testing.expect(!set.has(199));
}

test "HashSetOpen<int>: growth & rehash preserves membership" {
    const a = std.testing.allocator;
    var set = try HashSetOpen(i32, HashUtils.hashI32, HashUtils.eqlI32).init(a, 8);
    defer set.deinit();

    // Insert enough to trigger at least a couple of rehashes
    const N = 2000;
    var i: i32 = 0;
    while (i < N) : (i += 1) {
        try set.put(i);
    }
    try std.testing.expectEqual(N, set.size());

    // Verify random samples still present after rehashing
    try std.testing.expect(set.has(0));
    try std.testing.expect(set.has(1));
    try std.testing.expect(set.has(123));
    try std.testing.expect(set.has(1024));
    try std.testing.expect(set.has(N - 1));

    // Remove a span and verify
    var j: i32 = 100;
    while (j < 200) : (j += 1) {
        try set.remove(j);
    }
    try std.testing.expectEqual(N - 100, set.size());
    try std.testing.expect(!set.has(150));
}

fn eqlStr(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

test "HashSetOpen<string>: literals work; duplicates ignored" {
    const a = std.testing.allocator;
    var set = try HashSetOpen([]const u8, HashUtils.hashStr, eqlStr).init(a, 4);
    defer set.deinit();

    try set.put("alpha");
    try set.put("beta");
    try set.put("alpha"); // duplicate
    try set.put("gamma");

    try std.testing.expect(set.has("alpha"));
    try std.testing.expect(set.has("beta"));
    try std.testing.expect(set.has("gamma"));
    try std.testing.expectEqual(3, set.size());
}

test "HashSetOpen<string>: owned strings (remove then free to avoid leaks)" {
    const a = std.testing.allocator;
    var set = try HashSetOpen([]const u8, HashUtils.hashStr, eqlStr).init(a, 8);
    defer set.deinit();

    const s1 = try a.dupe(u8, "coffee");
    const s2 = try a.dupe(u8, "matcha");
    const s3 = try a.dupe(u8, "espresso");

    // NOTE: The set does not own the strings; we control their lifetime.
    try set.put(s1);
    try set.put(s2);
    try set.put(s3);
    try std.testing.expectEqual(3, set.size());

    try std.testing.expect(set.has("coffee"));
    try std.testing.expect(set.has("matcha"));

    // Remove and then free to keep the test leak-free
    try set.remove("coffee");
    try set.remove("matcha");
    try set.remove("espresso");

    a.free(s1);
    a.free(s2);
    a.free(s3);

    try std.testing.expectEqual(0, set.size());
}
