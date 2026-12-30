const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{});
    const target = b.standardTargetOptions(.{});

    // Modules
    const root_mod = b.addModule(.{
        .name = "<PROJ-NAME>",
        .root_source_file = .{
            .src_path = .{
                .owner = b,
                .sub_path = "src/root.zig",
            },
        },
        .optimize = optimize,
        .target = target,
    });

    const example_mod = b.createModule(.{
        .name = "example",
        .root_source_file = .{
            .src_path = .{
                .owner = b,
                .sub_path = "examples/main.zig"
            },
        },
    });


    example_mod.addImport("<PROJ-NAME>", root_mod);

    // Artifacts
    const exe = b.addExecutable(.{
        .name = "example",
        .root_module = example_mod,
    });

    const run = b.addRunArtifact(exe);

    const check = b.addLibrary(.{
        .name = "check-lib",
        .root_module = root_mod,
    });

    const fmt = b.addFmt(.{
        .paths = &.{
            "src/",
            "examples/",
        },
        .check = true,
    });

    const test_ = b.addTest(.{
        .name = "test",
        .root_module = root_mod,
    });

    // Steps
    const run_step = b.step("run", "Run the main executable program");
    run_step.dependOn(&run.step);

    const test_step = b.step("test", "Run the tests for the program");
    test_step.dependOn(&test_.step);
    test_step.dependOn(&fmt.step);

    const check_step = b.step("check", "Run Compiler checks for zls, without installing code");
    check_step.dependOn(&check.step);

    const install_step = b.getInstallStep();
    install_step.dependOn(&exe.step);
    install_step.dependOn(test_step);
}
