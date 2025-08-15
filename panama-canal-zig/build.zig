const std = @import("std");

pub fn build(b: *std.Build) !void {
    const exe = b.addExecutable(.{
        .name = "panamacanal",
        .root_source_file = b.path("src/main.zig"),
        .target = b.graph.host,
    });

    // Set any additional build options here
    // exe.addCSourceFile("path/to/source.c", &.{ .name = "source" });

    // Resolve the 'library' dependency.
    const library_dep = b.dependency("datastructures", .{});

    // Import the smaller 'add' and 'multiply' modules exported by the library.
    exe.root_module.addImport("queue", library_dep.module("queue"));
    exe.root_module.addImport("stack", library_dep.module("stack"));

    // Install the executable in the output directory
    b.installArtifact(exe);
    const run_exe = b.addRunArtifact(exe);
    const run_step = b.step("run", "Run the application");
    run_step.dependOn(&run_exe.step);
}

// This function is called when building the project.
pub fn main() !void {
    const builder = std.build.Builder.init();
    try build(&builder);
}
