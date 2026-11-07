const std = @import("std");

// -------- helpers: hashes & equality --------
pub fn hashI32(x: i32) u64 {
    return std.hash.Wyhash.hash(0, std.mem.asBytes(&x));
}

pub fn eqlI32(a: i32, b: i32) bool {
    return a == b;
}

pub fn hashStr(s: []const u8) u64 {
    return std.hash.Wyhash.hash(0, s);
}
// equality for strings: std.mem.eql(u8)

// Terrible hash to force collisions (everything maps to same bucket)
pub fn badHashI32(_: i32) u64 {
    return 0;
}
