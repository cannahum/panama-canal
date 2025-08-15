const std = @import("std");
const LinkedList = @import("./linked_list.zig").LinkedList;
const DataStructureErrors = @import("./errors.zig").DataStructureErrors;

pub fn HashSet(
    comptime Item: type,
    comptime hashFn: fn (Item) u64,
    comptime equalFn: fn (Item, Item) bool,
) type {
    return struct {
        const Self = @This();
        const Bucket = LinkedList(Item, equalFn, true);

        gpa: std.mem.Allocator,
        buckets: []Bucket,
        total_size: usize,

        pub fn init(gpa: std.mem.Allocator, capacity_hint: usize) !Self {
            const cap0_needed = if (capacity_hint == 0) 8 else capacity_hint;
            const cap = @max(8, std.math.ceilPowerOfTwo(usize, cap0_needed) catch 8);
            const buckets = try gpa.alloc(Bucket, cap);
            std.debug.assert(buckets.len != 0 and (buckets.len & (buckets.len - 1)) == 0);
            for (buckets) |*bucket| {
                bucket.* = Bucket.init(gpa);
            }
            return .{
                .gpa = gpa,
                .buckets = buckets,
                .total_size = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            // free all bucket nodes, then the buckets array
            for (self.buckets) |*b| b.deinit();
            self.gpa.free(self.buckets);
            self.* = undefined;
        }

        pub fn put(self: *Self, value: Item) !void {
            if (self.has(value)) return;
            if (self.needGrow()) try self.rehash(self.buckets.len * 2);
            const idx = self.bucketIndex(value);
            try self.buckets[idx].add(value);
            self.total_size += 1;
        }

        pub fn remove(self: *Self, value: Item) DataStructureErrors!void {
            const idx = self.bucketIndex(value);
            try self.buckets[idx].remove(value);
            self.total_size -= 1;
        }

        pub fn size(self: *Self) usize {
            return self.total_size;
        }

        pub fn numberOfBuckets(self: *Self) usize {
            return self.buckets.len;
        }

        pub fn numberOfNonEmptyBuckets(self: *Self) usize {
            // TODO: compute this
            return self.buckets.len;
        }

        pub fn maxNumberOfItemsInABucket(self: *Self) usize {
            // TODO: compute this
            return self.buckets.len;
        }

        pub fn has(self: *Self, value: Item) bool {
            const idx = self.bucketIndex(value);
            return self.buckets[idx].has(value);
        }

        // Internals
        fn bucketIndex(self: *Self, x: Item) usize {
            const mask_u64: u64 = @intCast(self.buckets.len - 1); // usize -> u64
            const idx_u64 = hashFn(x) & mask_u64; // keep in-range first
            return @as(usize, @intCast(idx_u64));
        }

        fn needGrow(self: *Self) bool {
            // grow at load factor ~0.75
            return (self.total_size + 1) * 4 > self.buckets.len * 3;
        }

        fn rehash(self: *Self, new_cap: usize) !void {
            var new_buckets = try self.gpa.alloc(Bucket, new_cap);
            for (new_buckets) |*bucket| {
                bucket.* = Bucket.init(self.gpa);
            }
            const mask_u64: u64 = @intCast(new_cap - 1);
            for (self.buckets) |*old_bucket| {
                while (old_bucket.popFrontNode()) |node| {
                    const idx_u64 = hashFn(node.value) & mask_u64;
                    const idx: usize = @as(usize, @intCast(idx_u64));
                    new_buckets[idx].pushFrontNode(node);
                } else |_| {}
            }
            // old buckets are now empty; just free their bucket array shell
            // (no nodes left to deinit)
            self.gpa.free(self.buckets);
            self.buckets = new_buckets;
            std.debug.assert(self.buckets.len != 0 and (self.buckets.len & (self.buckets.len - 1)) == 0);
        }
    };
}

// -------- helpers: hashes & equality --------
fn hashI32(x: i32) u64 {
    return std.hash.Wyhash.hash(0, std.mem.asBytes(&x));
}

fn eqlI32(a: i32, b: i32) bool {
    return a == b;
}

fn hashStr(s: []const u8) u64 {
    return std.hash.Wyhash.hash(0, s);
}
// equality for strings: std.mem.eql(u8)

// Terrible hash to force collisions (everything maps to same bucket)
fn badHashI32(_: i32) u64 {
    return 0;
}

// --------------------------------------------

test "HashSet<int>: init/deinit (no leaks)" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 0);
    defer set.deinit();

    try std.testing.expectEqual(0, set.size());
    try std.testing.expect(!set.has(123));
}

test "HashSet<int>: put/has/remove happy path" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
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

test "HashSet<int>: duplicate inserts don't increase size" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
    defer set.deinit();

    try set.put(42);
    try set.put(42);
    try set.put(42);

    try std.testing.expect(set.has(42));
    try std.testing.expectEqual(1, set.size());
}

test "HashSet<int>: remove on empty / not found returns ItemNotFound error" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
    defer set.deinit();

    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(999));
    try set.put(1);
    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(2));
}

test "HashSet<int>: heavy collisions via bad hash" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, badHashI32, eqlI32).init(a, 8);
    defer set.deinit();

    // All items collide into the same bucket; exercises chaining & remove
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

test "HashSet<int>: growth & rehash preserves membership" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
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

test "HashSet<string>: literals work; duplicates ignored" {
    const a = std.testing.allocator;
    var set = try HashSet([]const u8, hashStr, eqlStr).init(a, 4);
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

test "HashSet<string>: owned strings (remove then free to avoid leaks)" {
    const a = std.testing.allocator;
    var set = try HashSet([]const u8, hashStr, eqlStr).init(a, 8);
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
