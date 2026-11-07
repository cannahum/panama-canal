const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const ds_mod = b.addModule("datastructures", .{
        .root_source_file = b.path("src/lib/datastructures/mod.zig"),
    });
    const game_mod = b.addModule("gamelib", .{
        .root_source_file = b.path("src/lib/game/mod.zig"),
        .imports = &.{
            .{ .name = "datastructures", .module = ds_mod }, // <-- add this
        },
    });

    // Zig 0.15+: artifacts take a `root_module` instead of root_source_file/target/optimize.
    const exe = b.addExecutable(.{
        .name = "panamacanal",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "datastructures", .module = ds_mod },
                .{ .name = "gamelib", .module = game_mod },
            },
        }),
    });
    b.installArtifact(exe);

    // --- tests: one artifact per data-structure file ---
    const lib_files = [_][]const u8{
        "src/lib/datastructures/errors.zig",
        "src/lib/datastructures/linked_list.zig",
        "src/lib/datastructures/queue.zig",
        "src/lib/datastructures/stack.zig",
        "src/lib/datastructures/hash_set.zig",
        "src/lib/datastructures/hash_set_open.zig",
        "src/lib/game/grid.zig",
        "src/lib/game/board.zig",
    };

    const test_step = b.step("test", "Run unit tests");
    // `check` compiles everything without running it; zls uses it for build-on-save diagnostics.
    const check_step = b.step("check", "Compile only (for zls diagnostics)");
    check_step.dependOn(&exe.step);
    inline for (lib_files) |p| {
        const t = b.addTest(.{
            .root_module = b.createModule(.{
                .root_source_file = b.path(p),
                .target = target,
                .optimize = optimize,
                // add .{ .name = "gamelib", .module = game_mod } here if tests need it
                .imports = &.{.{ .name = "datastructures", .module = ds_mod }},
            }),
        });
        check_step.dependOn(&t.step);
        const run_t = b.addRunArtifact(t);
        test_step.dependOn(&run_t.step);
    }

    // --- `zig build run` convenience ---
    const run_exe = b.addRunArtifact(exe);
    b.step("run", "Run the application").dependOn(&run_exe.step);
}
