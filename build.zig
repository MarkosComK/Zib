//==============================================================================
// |‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾|
// |                                                                           |
// | ███████╗██╗██████╗  ────────── ZIB LIBRARY ────────                       |
// | ╚══███╔╝██║██╔══██╗                                                       |
// |   ███╔╝ ██║██████╔╝  Created: 2025-01-19 21:44:41                         |
// |  ███╔╝  ██║██╔══██╗  Last Updated: 2025-01-19 21:44:41                    |
// | ███████╗██║██████╔╝                                                       |
// | ╚══════╝╚═╝╚═════╝                                                        |
// |___________________________________________________________________________|
//==============================================================================

const std = @import("std");

pub fn build(b: *std.Build) void {
    // Set the target options for the build, which defines the architecture and platform.
    const target = b.standardTargetOptions(.{});

    // Set the optimization level for the build (e.g., Debug or Release).
    const optimize = b.standardOptimizeOption(.{});

    // Add a module named "zib" that can be imported by other Zig files.
    // aka. → @import("zib")
    // Other projects get it through the package manager:
    //   build.zig.zon → .dependencies = .{ .zib = .{ .path = "../Zib" } }
    //   build.zig     → b.dependency("zib", .{}).module("zib")
    const zib_mod = b.addModule("zib", .{
        .root_source_file = b.path("src/libzib.zig"),
        .target = target,
        .optimize = optimize,
    });

    // Add a static library named "zib" (zig-out/lib/libzib.a).
    // Since Zig 0.15 a library is built from a module instead of a source file.
    const lib = b.addLibrary(.{
        .name = "zib",
        .linkage = .static,
        .root_module = zib_mod,
    });

    // Install the generated library artifact to the output directory.
    b.installArtifact(lib);

    // Add an executable named "zibmain" at zig-out/bin/.
    // It imports the module directly, so it does not need to link libzib.a.
    const exe = b.addExecutable(.{
        .name = "zibmain",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "zib", .module = zib_mod }},
        }),
    });

    // Install the generated executable artifact to the output directory.
    b.installArtifact(exe);

    // Add a test configuration for running unit tests.
    // try: sh$ zig build test
    const main_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("tests/main_test.zig"),
            .target = target,
            .optimize = optimize,
            // file_test builds pipes with libc (implicit on macOS, needed on Linux).
            .link_libc = true,
            .imports = &.{.{ .name = "zib", .module = zib_mod }},
        }),
    });

    // Create a run artifact for executing the tests.
    const run_unit_tests = b.addRunArtifact(main_tests);

    // Define a step in the build process for running tests.
    const test_step = b.step("test", "Run library tests");

    // Make this test step depend on running unit tests before it completes.
    test_step.dependOn(&run_unit_tests.step);
}
