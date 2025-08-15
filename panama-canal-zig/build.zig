const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const ds_mod = b.addModule("datastructures", .{
        .root_source_file = b.path("src/lib/datastructures/mod.zig"),
    });

    const exe = b.addExecutable(.{
        .name = "panamacanal",
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    exe.root_module.addImport("datastructures", ds_mod);
    b.installArtifact(exe);

    // --- tests ---
    const tests = b.addTest(.{
        .root_source_file = b.path("src/tests.zig"), // see file below
        .target = target,
        .optimize = optimize,
    });
    tests.root_module.addImport("datastructures", ds_mod);

    const run_tests = b.addRunArtifact(tests);
    b.step("test", "Run unit tests").dependOn(&run_tests.step);

    // --- `zig build run` convenience ---
    const run_exe = b.addRunArtifact(exe);
    b.step("run", "Run the application").dependOn(&run_exe.step);
}
