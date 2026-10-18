const std = @import("std");
const windows = std.os.windows;

extern "kernel32" fn CreateEventW(?*anyopaque, c_int, c_int, [*:0]const u16) callconv(.winapi) ?windows.HANDLE;
extern "kernel32" fn OpenEventW(windows.DWORD, c_int, [*:0]const u16) callconv(.winapi) ?windows.HANDLE;
extern "kernel32" fn CloseHandle(windows.HANDLE) callconv(.winapi) c_int;
extern "kernel32" fn CreateFileW([*:0]const u16, u32, u32, ?*anyopaque, u32, u32, ?windows.HANDLE) callconv(.winapi) windows.HANDLE;
extern "kernel32" fn WriteFile(windows.HANDLE, [*]const u8, u32, ?*u32, ?*anyopaque) callconv(.winapi) c_int;

pub fn log(comptime fmt: []const u8, args: anytype) void {
    const c = @import("win32.zig");
    var path: [c.MAX_PATH + 32]u16 = undefined;
    const len = c.GetTempPathW(c.MAX_PATH, &path);
    if (len == 0 or len >= c.MAX_PATH) return;
    const name = std.unicode.utf8ToUtf16LeStringLiteral("EFU-debug.log");
    @memcpy(path[len..][0..name.len], name);
    path[len + name.len] = 0;
    const file = CreateFileW(path[0 .. len + name.len :0], 4, 3, null, 4, 0x80, null);
    if (file == c.INVALID_HANDLE_VALUE) return;
    defer _ = CloseHandle(file);
    var buffer: [768]u8 = undefined;
    const prefix = std.fmt.bufPrint(&buffer, "[{d} pid={d}] ", .{ c.GetTickCount64(), c.GetCurrentProcessId() }) catch return;
    const message = std.fmt.bufPrint(buffer[prefix.len..], fmt ++ "\r\n", args) catch return;
    var written: u32 = 0;
    _ = WriteFile(file, &buffer, @intCast(prefix.len + message.len), &written, null);
}

fn eventName(pid: u32, buffer: []u16) ?[:0]u16 {
    var text: [64]u8 = undefined;
    const name = std.fmt.bufPrint(&text, "Local\\EFU-1.6-Loaded-{d}", .{pid}) catch return null;
    return @import("win32.zig").wtf8ToWtf16LeZ(name, buffer) catch null;
}

pub fn signalLoaded(pid: u32) void {
    var buffer: [64]u16 = undefined;
    // Keep the event alive until the game exits, so repeated launches cannot inject twice.
    _ = CreateEventW(null, 1, 1, (eventName(pid, &buffer) orelse return).ptr);
}

pub fn isLoaded(pid: u32) bool {
    var buffer: [64]u16 = undefined;
    const handle = OpenEventW(0x00100000, 0, (eventName(pid, &buffer) orelse return false).ptr) orelse return false;
    _ = CloseHandle(handle);
    return true;
}

test "load marker is scoped to the game process" {
    var buffer: [64]u16 = undefined;
    try std.testing.expectEqualSlices(u16, std.unicode.utf8ToUtf16LeStringLiteral("Local\\EFU-1.6-Loaded-42"), eventName(42, &buffer).?);
    try std.testing.expect(!isLoaded(0));
    const pid = @import("win32.zig").GetCurrentProcessId();
    signalLoaded(pid);
    try std.testing.expect(isLoaded(pid));
}
