const std = @import("std");
const loader = @import("loader.zig");
const runtime = @import("runtime.zig");
const c = loader.c;

// Use the standard Windows parser to locate the tail; forward its original quoting unchanged.
fn commandTail(allocator: std.mem.Allocator, args: std.process.Args) !?[]const u16 {
    var it = try std.process.Args.Iterator.initAllocator(args, allocator);
    defer it.deinit();
    _ = it.skip();
    const mode = it.next() orelse return null;
    if (!std.ascii.eqlIgnoreCase(mode, "--steam")) return null;
    const tail = std.mem.trimStart(u16, args.vector[it.inner.index..], &.{ ' ', '\t' });
    _ = it.next() orelse return error.MissingSteamCommand;
    return tail;
}

pub fn runIfRequested(allocator: std.mem.Allocator, args: std.process.Args, embedded_dll: []const u8) !?u8 {
    var it = try std.process.Args.Iterator.initAllocator(args, allocator);
    defer it.deinit();
    _ = it.skip();
    const mode = it.next() orelse return null;
    const attach = std.ascii.eqlIgnoreCase(mode, "--attach");
    const tail = try commandTail(allocator, args);
    if (!attach and tail == null) return null;
    if (!attach) {
        const exe = it.next() orelse return error.MissingSteamCommand;
        if (!std.ascii.eqlIgnoreCase(std.fs.path.basename(exe), loader.target_exe_name) or
            !loader.validateGameExeOverridePath(exe)) return error.InvalidSteamExecutable;
    }

    runtime.log("{s} mode requested", .{if (attach) "Attach" else "Steam"});
    var pid = loader.findTargetProcess();
    if (attach) {
        if (pid == 0) return error.GameNotRunning;
    } else {
        if (pid != 0) return error.GameAlreadyRunning;
        const command = try allocator.dupeZ(u16, tail.?);
        defer allocator.free(command);
        const info = try loader.createProcessWide(null, command.ptr);
        defer loader.closeProcessInformation(&info);
        const start = c.GetTickCount64();
        while (pid == 0 and c.GetTickCount64() - start < 30_000) {
            pid = loader.findTargetProcess();
            if (pid == 0) c.Sleep(100);
        }
        if (pid == 0) return error.GameLaunchTimedOut;
    }
    if (runtime.isLoaded(pid)) return 0;
    const dll_path = try loader.writeEmbeddedDllToTemp(allocator, embedded_dll);
    defer allocator.free(dll_path);
    defer loader.deleteTempDll(allocator, dll_path);
    runtime.log("Injecting PID {d}", .{pid});
    try loader.injectDll(pid, dll_path);
    runtime.log("Mod ready; loader exiting", .{});
    return 0;
}

test "Steam command tail preserves quoting and game flags" {
    const args = std.process.Args{ .vector = std.unicode.utf8ToUtf16LeStringLiteral("\"C:\\Mods\\EFU.exe\" --steam \"C:\\Game Path\\Endfield.exe\" -force-d3d11 \"a\\\"b\" --silent") };
    try std.testing.expectEqualSlices(u16, std.unicode.utf8ToUtf16LeStringLiteral("\"C:\\Game Path\\Endfield.exe\" -force-d3d11 \"a\\\"b\" --silent"), (try commandTail(std.testing.allocator, args)).?);
    try std.testing.expectError(error.InvalidSteamExecutable, runIfRequested(std.testing.allocator, args, &.{}));
    const ordinary = std.process.Args{ .vector = std.unicode.utf8ToUtf16LeStringLiteral("EFU.exe --silent") };
    try std.testing.expect((try commandTail(std.testing.allocator, ordinary)) == null);
    const missing = std.process.Args{ .vector = std.unicode.utf8ToUtf16LeStringLiteral("EFU.exe --steam") };
    try std.testing.expectError(error.MissingSteamCommand, commandTail(std.testing.allocator, missing));
}
