// Runtime patch DLL
const std = @import("std");
const windows = std.os.windows;

const HMODULE = windows.HMODULE;
const HINSTANCE = windows.HINSTANCE;
const BOOL = windows.BOOL;
const DWORD = windows.DWORD;
const HANDLE = windows.HANDLE;
const HWND = windows.HWND;
const LPVOID = windows.LPVOID;
const SIZE_T = windows.SIZE_T;
const HDC = *opaque {};
const HBRUSH = *opaque {};
const HGDIOBJ = *opaque {};
const HMENU = *opaque {};
const ATOM = u16;
const UINT = c_uint;
const WPARAM = usize;
const LPARAM = isize;
const LRESULT = isize;

const DLL_PROCESS_ATTACH: DWORD = 1;
const MEM_COMMIT: DWORD = 0x00001000;
const MEM_RESERVE: DWORD = 0x00002000;
const PAGE_EXECUTE_READWRITE: DWORD = 0x40;
const VK_MENU: c_int = 0x12;
const VK_F12: c_int = 0x7B;
const VK_LMENU: c_int = 0xA4;
const VK_RMENU: c_int = 0xA5;
const KEY_DOWN_MASK: u16 = 0x8000;
const POLL: DWORD = 25;
const MASK_SCAN_IDLE_INTERVAL_MS: DWORD = 250;
const JUMP_SIZE: usize = 12;
const MAX_STOLEN_BYTES: usize = 32;
const WS_POPUP: DWORD = 0x80000000;
const WS_EX_TOPMOST: DWORD = 0x00000008;
const WS_EX_TOOLWINDOW: DWORD = 0x00000080;
const WS_EX_LAYERED: DWORD = 0x00080000;
const WS_EX_TRANSPARENT: DWORD = 0x00000020;
const SW_HIDE: c_int = 0;
const SW_SHOWNA: c_int = 8;
const SWP_NOSIZE: UINT = 0x0001;
const SWP_NOMOVE: UINT = 0x0002;
const SWP_NOACTIVATE: UINT = 0x0010;
const SWP_SHOWWINDOW: UINT = 0x0040;
const HWND_TOPMOST: HWND = @ptrFromInt(@as(usize, @bitCast(@as(isize, -1))));
const LWA_ALPHA: DWORD = 0x00000002;
const TRANSPARENT: c_int = 1;
const WM_DESTROY: UINT = 0x0002;
const PM_REMOVE: UINT = 0x0001;

const RECT = extern struct {
    left: c_long,
    top: c_long,
    right: c_long,
    bottom: c_long,
};

const POINT = extern struct {
    x: c_long,
    y: c_long,
};

const MSG = extern struct {
    hwnd: ?HWND,
    message: UINT,
    wParam: WPARAM,
    lParam: LPARAM,
    time: DWORD,
    pt: POINT,
};

const WNDPROC = *const fn (HWND, UINT, WPARAM, LPARAM) callconv(.winapi) LRESULT;

const WNDCLASSEXA = extern struct {
    cbSize: UINT,
    style: UINT,
    lpfnWndProc: ?WNDPROC,
    cbClsExtra: c_int,
    cbWndExtra: c_int,
    hInstance: ?HINSTANCE,
    hIcon: ?*anyopaque,
    hCursor: ?*anyopaque,
    hbrBackground: ?HBRUSH,
    lpszMenuName: ?[*:0]const u8,
    lpszClassName: [*:0]const u8,
    hIconSm: ?*anyopaque,
};

extern "kernel32" fn GetModuleHandleA(lpModuleName: ?[*:0]const u8) callconv(.winapi) ?HMODULE;
extern "kernel32" fn GetProcAddress(hModule: HMODULE, lpProcName: [*:0]const u8) callconv(.winapi) ?*anyopaque;
extern "kernel32" fn Sleep(dwMilliseconds: DWORD) callconv(.winapi) void;
extern "kernel32" fn GetTickCount64() callconv(.winapi) u64;
extern "kernel32" fn GetCurrentProcess() callconv(.winapi) HANDLE;
extern "kernel32" fn GetCurrentProcessId() callconv(.winapi) DWORD;
extern "kernel32" fn FlushInstructionCache(hProcess: HANDLE, lpBaseAddress: ?*const anyopaque, dwSize: SIZE_T) callconv(.winapi) BOOL;
extern "kernel32" fn VirtualAlloc(lpAddress: ?LPVOID, dwSize: SIZE_T, flAllocationType: DWORD, flProtect: DWORD) callconv(.winapi) ?LPVOID;
extern "kernel32" fn VirtualProtect(lpAddress: LPVOID, dwSize: SIZE_T, flNewProtect: DWORD, lpflOldProtect: *DWORD) callconv(.winapi) BOOL;
extern "kernel32" fn CloseHandle(hObject: HANDLE) callconv(.winapi) BOOL;
extern "kernel32" fn CreateThread(
    lpThreadAttributes: ?*anyopaque,
    dwStackSize: SIZE_T,
    lpStartAddress: *const fn (?*anyopaque) callconv(.winapi) DWORD,
    lpParameter: ?*anyopaque,
    dwCreationFlags: DWORD,
    lpThreadId: ?*DWORD,
) callconv(.winapi) ?HANDLE;
extern "kernel32" fn DisableThreadLibraryCalls(hLibModule: HMODULE) callconv(.winapi) BOOL;
extern "gdi32" fn CreateSolidBrush(color: DWORD) callconv(.winapi) ?HBRUSH;
extern "gdi32" fn DeleteObject(obj: HGDIOBJ) callconv(.winapi) BOOL;
extern "gdi32" fn SetBkMode(hdc: HDC, mode: c_int) callconv(.winapi) c_int;
extern "gdi32" fn SetTextColor(hdc: HDC, color: DWORD) callconv(.winapi) DWORD;
extern "gdi32" fn TextOutA(hdc: HDC, x: c_int, y: c_int, lpString: [*]const u8, c: c_int) callconv(.winapi) BOOL;
extern "user32" fn RegisterClassExA(wcx: *const WNDCLASSEXA) callconv(.winapi) ATOM;
extern "user32" fn CreateWindowExA(dwExStyle: DWORD, lpClassName: [*:0]const u8, lpWindowName: [*:0]const u8, dwStyle: DWORD, x: c_int, y: c_int, nWidth: c_int, nHeight: c_int, hWndParent: ?HWND, hMenu: ?HMENU, hInstance: ?HINSTANCE, lpParam: ?*anyopaque) callconv(.winapi) ?HWND;
extern "user32" fn DefWindowProcA(hwnd: HWND, msg: UINT, wParam: WPARAM, lParam: LPARAM) callconv(.winapi) LRESULT;
extern "user32" fn ShowWindow(hwnd: HWND, nCmdShow: c_int) callconv(.winapi) BOOL;
extern "user32" fn SetLayeredWindowAttributes(hwnd: HWND, crKey: DWORD, bAlpha: u8, dwFlags: DWORD) callconv(.winapi) BOOL;
extern "user32" fn SetWindowPos(hwnd: HWND, hwndInsertAfter: ?HWND, X: c_int, Y: c_int, cx: c_int, cy: c_int, uFlags: UINT) callconv(.winapi) BOOL;
extern "user32" fn GetWindowRect(hwnd: HWND, lpRect: *RECT) callconv(.winapi) BOOL;
extern "user32" fn GetDC(hwnd: HWND) callconv(.winapi) ?HDC;
extern "user32" fn ReleaseDC(hwnd: HWND, hdc: HDC) callconv(.winapi) c_int;
extern "user32" fn FillRect(hDC: HDC, lprc: *const RECT, hbr: HBRUSH) callconv(.winapi) c_int;
extern "user32" fn PeekMessageA(lpMsg: *MSG, hWnd: ?HWND, wMsgFilterMin: UINT, wMsgFilterMax: UINT, wRemoveMsg: UINT) callconv(.winapi) BOOL;
extern "user32" fn TranslateMessage(lpMsg: *const MSG) callconv(.winapi) BOOL;
extern "user32" fn DispatchMessageA(lpMsg: *const MSG) callconv(.winapi) LRESULT;
extern "user32" fn GetAsyncKeyState(vKey: c_int) callconv(.winapi) c_short;
extern "user32" fn GetForegroundWindow() callconv(.winapi) ?HWND;
extern "user32" fn GetWindowThreadProcessId(hwnd: HWND, lpdw_process_id: ?*DWORD) callconv(.winapi) DWORD;
extern "user32" fn IsIconic(hwnd: HWND) callconv(.winapi) BOOL;

const Il2CppDomainGetFn = *const fn () callconv(.c) ?*anyopaque;
const Il2CppThreadAttachFn = *const fn (?*anyopaque) callconv(.c) ?*anyopaque;
const Il2CppDomainAssemblyOpenFn = *const fn (?*anyopaque, [*:0]const u8) callconv(.c) ?*anyopaque;
const Il2CppAssemblyGetImageFn = *const fn (?*anyopaque) callconv(.c) ?*anyopaque;
const Il2CppClassFromNameFn = *const fn (?*anyopaque, [*:0]const u8, [*:0]const u8) callconv(.c) ?*anyopaque;
const Il2CppClassGetMethodFromNameFn = *const fn (?*anyopaque, [*:0]const u8, c_int) callconv(.c) ?*Il2CppMethodInfo;
const Il2CppClassGetTypeFn = *const fn (?*anyopaque) callconv(.c) ?*anyopaque;
const Il2CppTypeGetObjectFn = *const fn (?*anyopaque) callconv(.c) ?*anyopaque;
const Il2CppRuntimeInvokeFn = *const fn (?*Il2CppMethodInfo, ?*anyopaque, ?[*]?*anyopaque, ?*?*anyopaque) callconv(.c) ?*anyopaque;
const Il2CppStringCharsFn = *const fn (?*anyopaque) callconv(.c) ?[*]const u16;
const Il2CppStringLengthFn = *const fn (?*anyopaque) callconv(.c) c_int;
const InstanceVoidMethod = *const fn (?*anyopaque, ?*Il2CppMethodInfo) callconv(.c) void;
const StaticVoidMethod = *const fn (?*Il2CppMethodInfo) callconv(.c) void;
const SetEntityDitherMethod = *const fn (?*anyopaque, f32, i32, ?*Il2CppMethodInfo) callconv(.c) void;

const Il2CppMethodInfo = extern struct {
    address: usize,
};

const PatchTargets = struct {
    evaluate: *Il2CppMethodInfo,
    force_clear: *Il2CppMethodInfo,
    set_entity_dither: ?*Il2CppMethodInfo,
    execute_tasks: ?*Il2CppMethodInfo,
    sync_exec: ?*Il2CppMethodInfo,
    mask: MaskPatchTargets,
};

const Hook = struct {
    target: ?*u8 = null,
    trampoline: ?LPVOID = null,
    original: [MAX_STOLEN_BYTES]u8 = [_]u8{0} ** MAX_STOLEN_BYTES,
    len: usize = 0,
};

const MaskPatchTargets = struct {
    runtime_invoke: Il2CppRuntimeInvokeFn,
    string_chars: Il2CppStringCharsFn,
    string_length: Il2CppStringLengthFn,
    renderer_type: ?*anyopaque,
    skinned_renderer_type: ?*anyopaque,
    mesh_filter_type: ?*anyopaque,
    find_objects_of_type: *Il2CppMethodInfo,
    object_get_name: *Il2CppMethodInfo,
    component_get_component: ?*Il2CppMethodInfo,
    renderer_set_enabled: *Il2CppMethodInfo,
    renderer_get_shared_material: ?*Il2CppMethodInfo,
    skinned_get_shared_mesh: *Il2CppMethodInfo,
    mesh_filter_get_shared_mesh: ?*Il2CppMethodInfo,
    mesh_get_name: *Il2CppMethodInfo,
};

const Il2CppArray = extern struct {
    klass: ?*anyopaque,
    monitor: ?*anyopaque,
    bounds: ?*anyopaque,
    max_length: usize,
};

var g_enabled = true;
var g_scan_in_progress = false;
var g_force_clear_method: ?*Il2CppMethodInfo = null;
var g_mask_targets: ?MaskPatchTargets = null;
var g_camera_hook = Hook{};
var g_entity_dither_hook = Hook{};
var g_execute_tasks_hook = Hook{};
var g_sync_exec_hook = Hook{};
var g_last_mask_scan_tick: u64 = 0;
var g_toast_window: ?HWND = null;
var g_toast_class_registered = false;
var g_toast_ms_remaining: DWORD = 0;
var g_toast_text: [160]u8 = [_]u8{0} ** 160;
var g_toast_text_len: usize = 0;
var g_dll_instance: ?HINSTANCE = null;

fn winBool(value: bool) BOOL {
    return switch (@typeInfo(BOOL)) {
        .int => if (value) 1 else 0,
        .bool => value,
        .@"enum" => if (value) @enumFromInt(1) else @enumFromInt(0),
        else => @compileError("Unsupported Windows BOOL representation"),
    };
}

fn keyDown(vkey: c_int) bool {
    return (@as(u16, @bitCast(GetAsyncKeyState(vkey))) & KEY_DOWN_MASK) != 0;
}

fn altDown() bool {
    return keyDown(VK_MENU) or keyDown(VK_LMENU) or keyDown(VK_RMENU);
}

fn hotkeyWindowActive() bool {
    const window = GetForegroundWindow() orelse return false;
    if (IsIconic(window) != winBool(false)) return false;

    var process_id: DWORD = 0;
    _ = GetWindowThreadProcessId(window, &process_id);
    return process_id == GetCurrentProcessId();
}

fn toastWndProc(hwnd: HWND, msg: UINT, wparam: WPARAM, lparam: LPARAM) callconv(.winapi) LRESULT {
    switch (msg) {
        WM_DESTROY => {
            if (g_toast_window == hwnd) g_toast_window = null;
            return 0;
        },
        else => return DefWindowProcA(hwnd, msg, wparam, lparam),
    }
}

fn ensureToastWindow() ?HWND {
    if (g_toast_window) |hwnd| return hwnd;

    const class_name = "EFUEndminToast\x00";
    if (!g_toast_class_registered) {
        var wc = WNDCLASSEXA{
            .cbSize = @sizeOf(WNDCLASSEXA),
            .style = 0,
            .lpfnWndProc = toastWndProc,
            .cbClsExtra = 0,
            .cbWndExtra = 0,
            .hInstance = g_dll_instance,
            .hIcon = null,
            .hCursor = null,
            .hbrBackground = null,
            .lpszMenuName = null,
            .lpszClassName = class_name,
            .hIconSm = null,
        };
        if (RegisterClassExA(&wc) == 0) return null;
        g_toast_class_registered = true;
    }

    const hwnd = CreateWindowExA(
        WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_LAYERED | WS_EX_TRANSPARENT,
        class_name,
        "EFU Toast\x00",
        WS_POPUP,
        40,
        40,
        360,
        46,
        null,
        null,
        g_dll_instance,
        null,
    ) orelse return null;
    _ = SetLayeredWindowAttributes(hwnd, 0, 225, LWA_ALPHA);
    g_toast_window = hwnd;
    return hwnd;
}

fn pumpToastMessages() void {
    var msg: MSG = undefined;
    while (PeekMessageA(&msg, g_toast_window, 0, 0, PM_REMOVE) != winBool(false)) {
        _ = TranslateMessage(&msg);
        _ = DispatchMessageA(&msg);
    }
}

fn positionToast(hwnd: HWND) void {
    const game_window = GetForegroundWindow() orelse return;
    var rect: RECT = undefined;
    if (GetWindowRect(game_window, &rect) == winBool(false)) return;
    const width: c_int = 360;
    const height: c_int = 46;
    const x: c_int = rect.left + @divTrunc((rect.right - rect.left) - width, 2);
    const y: c_int = rect.top + 54;
    _ = SetWindowPos(hwnd, HWND_TOPMOST, x, y, width, height, SWP_NOACTIVATE | SWP_SHOWWINDOW);
}

fn drawToastLine(hdc: HDC, y: c_int, text: []const u8, color: DWORD) void {
    _ = SetTextColor(hdc, color);
    _ = TextOutA(hdc, 14, y, text.ptr, @intCast(text.len));
}

fn showToast(text: []const u8) void {
    const n = @min(text.len, g_toast_text.len);
    @memcpy(g_toast_text[0..n], text[0..n]);
    g_toast_text_len = n;
    g_toast_ms_remaining = 1600;
    drawToast();
}

fn drawToast() void {
    if (g_toast_ms_remaining == 0) {
        if (g_toast_window) |hwnd| _ = ShowWindow(hwnd, SW_HIDE);
        return;
    }

    const hwnd = ensureToastWindow() orelse return;
    positionToast(hwnd);
    _ = ShowWindow(hwnd, SW_SHOWNA);
    pumpToastMessages();

    const hdc = GetDC(hwnd) orelse return;
    defer _ = ReleaseDC(hwnd, hdc);

    var rect = RECT{ .left = 0, .top = 0, .right = 360, .bottom = 46 };
    const brush = CreateSolidBrush(0x202020) orelse return;
    defer _ = DeleteObject(@ptrCast(brush));
    _ = FillRect(hdc, &rect, brush);
    _ = SetBkMode(hdc, TRANSPARENT);

    drawToastLine(hdc, 8, "EFU Endministrator Mask", 0xA8FFF0);
    drawToastLine(hdc, 25, g_toast_text[0..g_toast_text_len], 0xFFFFFF);
}

fn il2cppArrayLen(array_object: ?*anyopaque) usize {
    const array: *Il2CppArray = @ptrCast(@alignCast(array_object orelse return 0));
    return array.max_length;
}

fn il2cppArrayElement(array_object: ?*anyopaque, index: usize) ?*anyopaque {
    const array: *Il2CppArray = @ptrCast(@alignCast(array_object orelse return null));
    if (index >= array.max_length) return null;
    const base = @intFromPtr(array) + @sizeOf(Il2CppArray);
    const slot: *?*anyopaque = @ptrFromInt(base + index * @sizeOf(?*anyopaque));
    return slot.*;
}

fn invoke(targets: *const MaskPatchTargets, method: *Il2CppMethodInfo, instance: ?*anyopaque, params: ?[*]?*anyopaque) ?*anyopaque {
    var exception: ?*anyopaque = null;
    const result = targets.runtime_invoke(method, instance, params, &exception);
    if (exception != null) return null;
    return result;
}

fn utf16ContainsAsciiIgnoreCase(chars: [*]const u16, len: usize, needle: []const u8) bool {
    if (needle.len == 0 or len < needle.len) return false;
    var i: usize = 0;
    while (i + needle.len <= len) : (i += 1) {
        var ok = true;
        for (needle, 0..) |needle_ch, j| {
            const value = chars[i + j];
            if (value > 0x7F or std.ascii.toLower(@as(u8, @intCast(value))) != std.ascii.toLower(needle_ch)) {
                ok = false;
                break;
            }
        }
        if (ok) return true;
    }
    return false;
}

fn stringContains(targets: *const MaskPatchTargets, string_object: ?*anyopaque, needle: []const u8) bool {
    if (string_object == null) return false;
    const raw_len = targets.string_length(string_object);
    if (raw_len <= 0) return false;
    const chars = targets.string_chars(string_object) orelse return false;
    return utf16ContainsAsciiIgnoreCase(chars, @intCast(raw_len), needle);
}

fn rendererSharedMesh(targets: *const MaskPatchTargets, renderer: ?*anyopaque) ?*anyopaque {
    if (renderer == null) return null;

    if (invoke(targets, targets.skinned_get_shared_mesh, renderer, null)) |mesh| {
        return mesh;
    }

    const mesh_filter_type = targets.mesh_filter_type orelse return null;
    const component_get_component = targets.component_get_component orelse return null;
    const mesh_filter_get_shared_mesh = targets.mesh_filter_get_shared_mesh orelse return null;
    var args = [_]?*anyopaque{mesh_filter_type};
    const mesh_filter = invoke(targets, component_get_component, renderer, &args) orelse return null;
    return invoke(targets, mesh_filter_get_shared_mesh, mesh_filter, null);
}

fn objectOrMeshContains(targets: *const MaskPatchTargets, object_name: ?*anyopaque, mesh_name: ?*anyopaque, material_name: ?*anyopaque, needle: []const u8) bool {
    return stringContains(targets, object_name, needle) or
        stringContains(targets, mesh_name, needle) or
        stringContains(targets, material_name, needle);
}

fn rendererNameContains(targets: *const MaskPatchTargets, renderer: ?*anyopaque, needle: []const u8) bool {
    if (renderer == null) return false;
    return stringContains(targets, invoke(targets, targets.object_get_name, renderer, null), needle);
}

fn endminRendererNames(targets: *const MaskPatchTargets, renderer: ?*anyopaque, object_name_out: *?*anyopaque, mesh_name_out: *?*anyopaque) bool {
    if (renderer == null) return false;

    const object_name = invoke(targets, targets.object_get_name, renderer, null);
    const material = if (targets.renderer_get_shared_material) |method| invoke(targets, method, renderer, null) else null;
    const material_name = invoke(targets, targets.object_get_name, material, null);
    const mesh = rendererSharedMesh(targets, renderer);
    const mesh_name = if (mesh) |mesh_object| invoke(targets, targets.mesh_get_name, mesh_object, null) else null;
    object_name_out.* = object_name;
    mesh_name_out.* = mesh_name;

    return objectOrMeshContains(targets, object_name, mesh_name, material_name, "endminf") or
        objectOrMeshContains(targets, object_name, mesh_name, material_name, "endminm");
}

fn rendererLooksLikeEndminMask(targets: *const MaskPatchTargets, renderer: ?*anyopaque) bool {
    const fast_endmin = rendererNameContains(targets, renderer, "endminf") or rendererNameContains(targets, renderer, "endminm");
    if (fast_endmin and (rendererNameContains(targets, renderer, "cloth_03") or rendererNameContains(targets, renderer, "cloth_05"))) {
        return true;
    }

    var object_name: ?*anyopaque = null;
    var mesh_name: ?*anyopaque = null;
    if (!endminRendererNames(targets, renderer, &object_name, &mesh_name)) return false;

    return objectOrMeshContains(targets, object_name, mesh_name, null, "cloth_03") or
        objectOrMeshContains(targets, object_name, mesh_name, null, "cloth_05");
}

fn setRendererEnabled(targets: *const MaskPatchTargets, renderer: ?*anyopaque, enabled: bool) void {
    var enabled_arg = enabled;
    var args = [_]?*anyopaque{@ptrCast(&enabled_arg)};
    _ = invoke(targets, targets.renderer_set_enabled, renderer, &args);
}

fn scanAndHideEndminMask() void {
    if (@atomicRmw(bool, &g_scan_in_progress, .Xchg, true, .acq_rel)) return;
    defer @atomicStore(bool, &g_scan_in_progress, false, .release);

    const targets = &(g_mask_targets orelse return);
    const type_arg = targets.skinned_renderer_type orelse targets.renderer_type orelse return;
    var args = [_]?*anyopaque{type_arg};
    const array_object = invoke(targets, targets.find_objects_of_type, null, &args) orelse return;

    const count = il2cppArrayLen(array_object);
    var index: usize = 0;
    while (index < count) : (index += 1) {
        const renderer = il2cppArrayElement(array_object, index);
        if (rendererLooksLikeEndminMask(targets, renderer)) setRendererEnabled(targets, renderer, false);
    }
}

fn waitForModule(module_name: [*:0]const u8) HMODULE {
    var handle: ?HMODULE = null;
    while (handle == null) {
        handle = GetModuleHandleA(module_name);
        Sleep(200);
    }
    Sleep(2000);
    return handle.?;
}

fn readU32(bytes: [*]const u8, index: usize) u32 {
    return @as(u32, bytes[index]) |
        (@as(u32, bytes[index + 1]) << 8) |
        (@as(u32, bytes[index + 2]) << 16) |
        (@as(u32, bytes[index + 3]) << 24);
}

fn readI32(bytes: [*]const u8, index: usize) i32 {
    return @bitCast(readU32(bytes, index));
}

fn jumpOffset(base: usize, instruction_len: usize, offset: i32) usize {
    return base + instruction_len +% @as(usize, @bitCast(@as(isize, offset)));
}

fn resolveThunk(target: *u8) *u8 {
    const bytes: [*]const u8 = @ptrCast(target);
    if (bytes[0] == 0xE9) return @ptrFromInt(jumpOffset(@intFromPtr(target), 5, readI32(bytes, 1)));
    if (bytes[0] == 0xEB) return @ptrFromInt(jumpOffset(@intFromPtr(target), 2, @as(i8, @bitCast(bytes[1]))));
    if (bytes[0] == 0xFF and bytes[1] == 0x25) {
        const address_ptr: *align(1) const usize = @ptrFromInt(jumpOffset(@intFromPtr(target), 6, readI32(bytes, 2)));
        return @ptrFromInt(address_ptr.*);
    }
    return target;
}

fn hasModRm(opcode: u8) bool {
    return switch (opcode) {
        0x01, 0x03, 0x21, 0x23, 0x29, 0x2B, 0x31, 0x33, 0x39, 0x3B, 0x63, 0x69, 0x6B, 0x80, 0x81, 0x83, 0x85, 0x87, 0x88, 0x89, 0x8A, 0x8B, 0x8D, 0xC6, 0xC7 => true,
        else => false,
    };
}

fn modRmLen(bytes: [*]const u8, index: usize) ?usize {
    const modrm = bytes[index];
    const mode = modrm >> 6;
    const rm = modrm & 0x07;
    var len: usize = 1;

    if (mode != 3 and rm == 4) {
        const sib = bytes[index + len];
        len += 1;
        if (mode == 0 and (sib & 0x07) == 5) return null;
    } else if (mode == 0 and rm == 5) {
        return null;
    }

    if (mode == 1) len += 1;
    if (mode == 2) len += 4;
    return len;
}

fn instructionLen(bytes: [*]const u8, start: usize) ?usize {
    var index = start;
    var rex_w = false;

    while (true) {
        const byte = bytes[index];
        switch (byte) {
            0x40...0x4F => {
                rex_w = (byte & 0x08) != 0;
                index += 1;
            },
            0x26, 0x2E, 0x36, 0x3E, 0x64, 0x65, 0x66, 0x67, 0xF2, 0xF3 => index += 1,
            else => break,
        }
    }

    const opcode = bytes[index];
    var len: usize = index - start + 1;

    switch (opcode) {
        0x50...0x5F, 0x90 => return len,
        0x68 => return len + 4,
        0x6A => return len + 1,
        0xB8...0xBF => return len + if (rex_w) @as(usize, 8) else 4,
        0xE8, 0xE9, 0xEB => return null,
        0x0F => {
            const next = bytes[index + 1];
            len += 1;
            switch (next) {
                0x1F => return len + (modRmLen(bytes, index + 2) orelse return null),
                0x80...0x8F => return null,
                else => return null,
            }
        },
        else => {},
    }

    if (!hasModRm(opcode)) return null;

    len += modRmLen(bytes, index + 1) orelse return null;
    switch (opcode) {
        0x69, 0x81, 0xC7 => len += 4,
        0x6B, 0x80, 0x83, 0xC6 => len += 1,
        else => {},
    }
    return len;
}

fn patchLen(target: *const u8) ?usize {
    const bytes: [*]const u8 = @ptrCast(target);
    var len: usize = 0;
    while (len < JUMP_SIZE) {
        len += instructionLen(bytes, len) orelse return null;
        if (len > MAX_STOLEN_BYTES) return null;
    }
    return len;
}

fn writeAbsoluteJump(dst: []u8, address: usize) void {
    dst[0] = 0x48;
    dst[1] = 0xB8;
    const value: u64 = @intCast(address);
    inline for (0..8) |i| {
        dst[2 + i] = @intCast((value >> (i * 8)) & 0xFF);
    }
    dst[10] = 0xFF;
    dst[11] = 0xE0;
}

fn installJumpHook(hook: *Hook, target: *u8, replacement_addr: usize) bool {
    const resolved_target = resolveThunk(target);
    const len = patchLen(resolved_target) orelse return false;
    const trampoline = VirtualAlloc(null, len + JUMP_SIZE, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE) orelse return false;
    const original_bytes = @as([*]const u8, @ptrCast(resolved_target))[0..len];
    const trampoline_bytes = @as([*]u8, @ptrCast(trampoline))[0 .. len + JUMP_SIZE];

    @memcpy(hook.original[0..len], original_bytes);
    @memcpy(trampoline_bytes[0..len], original_bytes);
    writeAbsoluteJump(trampoline_bytes[len .. len + JUMP_SIZE], @intFromPtr(resolved_target) + len);

    hook.target = resolved_target;
    hook.trampoline = trampoline;
    hook.len = len;

    var old_protect: DWORD = 0;
    if (VirtualProtect(resolved_target, len, PAGE_EXECUTE_READWRITE, &old_protect) == winBool(false)) return false;

    const target_bytes = @as([*]u8, @ptrCast(resolved_target))[0..len];
    writeAbsoluteJump(target_bytes[0..JUMP_SIZE], replacement_addr);
    if (len > JUMP_SIZE) @memset(target_bytes[JUMP_SIZE..len], 0x90);
    _ = FlushInstructionCache(GetCurrentProcess(), resolved_target, len);
    _ = VirtualProtect(resolved_target, len, old_protect, &old_protect);
    return true;
}

fn resolvePatchTargets() ?PatchTargets {
    const game_assembly = waitForModule("GameAssembly.dll");

    const domain_get: Il2CppDomainGetFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_domain_get") orelse return null);
    const thread_attach: Il2CppThreadAttachFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_thread_attach") orelse return null);
    const assembly_open: Il2CppDomainAssemblyOpenFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_domain_assembly_open") orelse return null);
    const assembly_get_image: Il2CppAssemblyGetImageFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_assembly_get_image") orelse return null);
    const class_from_name: Il2CppClassFromNameFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_class_from_name") orelse return null);
    const method_from_name: Il2CppClassGetMethodFromNameFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_class_get_method_from_name") orelse return null);
    const class_get_type: Il2CppClassGetTypeFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_class_get_type") orelse return null);
    const type_get_object: Il2CppTypeGetObjectFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_type_get_object") orelse return null);
    const runtime_invoke: Il2CppRuntimeInvokeFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_runtime_invoke") orelse return null);
    const string_chars: Il2CppStringCharsFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_string_chars") orelse return null);
    const string_length: Il2CppStringLengthFn = @ptrCast(GetProcAddress(game_assembly, "il2cpp_string_length") orelse return null);

    const domain = domain_get() orelse return null;
    _ = thread_attach(domain);
    const assembly = assembly_open(domain, "Gameplay.Beyond.dll") orelse return null;
    const image = assembly_get_image(assembly) orelse return null;
    const camera_class = class_from_name(image, "Beyond.Gameplay.View", "CameraMono") orelse return null;
    const view_utils_class = class_from_name(image, "Beyond.Gameplay.View", "ViewUtils");
    const evaluate = method_from_name(camera_class, "EvaluateAllTouchedEntities", 0) orelse return null;
    const force_clear = method_from_name(camera_class, "ForceClearDither", 0) orelse return null;
    const set_entity_dither = if (view_utils_class) |klass| method_from_name(klass, "SetEntityDither", 3) else null;

    const unity_assembly = assembly_open(domain, "UnityEngine.CoreModule.dll") orelse return null;
    const unity_image = assembly_get_image(unity_assembly) orelse return null;
    const object_class = class_from_name(unity_image, "UnityEngine", "Object") orelse return null;
    const synchronization_context_class = class_from_name(unity_image, "UnityEngine", "UnitySynchronizationContext");
    const execute_tasks = if (synchronization_context_class) |klass| method_from_name(klass, "ExecuteTasks", 0) else null;
    const sync_exec = if (synchronization_context_class) |klass| method_from_name(klass, "Exec", 0) else null;
    const component_class = class_from_name(unity_image, "UnityEngine", "Component") orelse return null;
    const renderer_class = class_from_name(unity_image, "UnityEngine", "Renderer") orelse return null;
    const skinned_class = class_from_name(unity_image, "UnityEngine", "SkinnedMeshRenderer") orelse return null;
    const mesh_filter_class = class_from_name(unity_image, "UnityEngine", "MeshFilter");
    const mesh_class = class_from_name(unity_image, "UnityEngine", "Mesh") orelse return null;
    const renderer_type = type_get_object(class_get_type(renderer_class) orelse return null) orelse return null;
    const skinned_type = type_get_object(class_get_type(skinned_class) orelse return null) orelse return null;
    const mesh_filter_type = if (mesh_filter_class) |klass|
        type_get_object(class_get_type(klass) orelse null)
    else
        null;
    const find_objects = method_from_name(object_class, "FindObjectsOfType", 1) orelse return null;
    const object_get_name = method_from_name(object_class, "get_name", 0) orelse return null;
    const component_get_component = method_from_name(component_class, "GetComponent", 1);
    const renderer_set_enabled = method_from_name(renderer_class, "set_enabled", 1) orelse return null;
    const renderer_get_shared_material = method_from_name(renderer_class, "get_sharedMaterial", 0);
    const skinned_get_shared_mesh = method_from_name(skinned_class, "get_sharedMesh", 0) orelse return null;
    const mesh_filter_get_shared_mesh = if (mesh_filter_class) |klass| method_from_name(klass, "get_sharedMesh", 0) else null;
    const mesh_get_name = method_from_name(mesh_class, "get_name", 0) orelse return null;

    if (evaluate.address == 0 or force_clear.address == 0) return null;
    return .{
        .evaluate = evaluate,
        .force_clear = force_clear,
        .set_entity_dither = set_entity_dither,
        .execute_tasks = execute_tasks,
        .sync_exec = sync_exec,
        .mask = .{
            .runtime_invoke = runtime_invoke,
            .string_chars = string_chars,
            .string_length = string_length,
            .renderer_type = renderer_type,
            .skinned_renderer_type = skinned_type,
            .mesh_filter_type = mesh_filter_type,
            .find_objects_of_type = find_objects,
            .object_get_name = object_get_name,
            .component_get_component = component_get_component,
            .renderer_set_enabled = renderer_set_enabled,
            .renderer_get_shared_material = renderer_get_shared_material,
            .skinned_get_shared_mesh = skinned_get_shared_mesh,
            .mesh_filter_get_shared_mesh = mesh_filter_get_shared_mesh,
            .mesh_get_name = mesh_get_name,
        },
    };
}

fn runMainThreadMaskWork() void {
    const now = GetTickCount64();
    if (now -% g_last_mask_scan_tick < MASK_SCAN_IDLE_INTERVAL_MS) return;
    if (!hotkeyWindowActive()) return;

    g_last_mask_scan_tick = now;
    scanAndHideEndminMask();
}

fn cameraEvaluateHook(instance: ?*anyopaque, method_info: ?*Il2CppMethodInfo) callconv(.c) void {
    const trampoline = g_camera_hook.trampoline orelse return;
    const original: InstanceVoidMethod = @ptrCast(trampoline);
    original(instance, method_info);

    if (!@atomicLoad(bool, &g_enabled, .acquire)) return;
    const method = g_force_clear_method orelse return;
    const force_clear: InstanceVoidMethod = @ptrFromInt(method.address);
    force_clear(instance, method);
}

fn setEntityDitherHook(entity: ?*anyopaque, alpha: f32, source: i32, method_info: ?*Il2CppMethodInfo) callconv(.c) void {
    const trampoline = g_entity_dither_hook.trampoline orelse return;
    const original: SetEntityDitherMethod = @ptrCast(trampoline);
    original(entity, if (@atomicLoad(bool, &g_enabled, .acquire)) 1.0 else alpha, source, method_info);
}

fn unityExecuteTasksHook(method_info: ?*Il2CppMethodInfo) callconv(.c) void {
    const trampoline = g_execute_tasks_hook.trampoline orelse return;
    const original: StaticVoidMethod = @ptrCast(trampoline);
    original(method_info);
    runMainThreadMaskWork();
}

fn unitySynchronizationExecHook(instance: ?*anyopaque, method_info: ?*Il2CppMethodInfo) callconv(.c) void {
    const trampoline = g_sync_exec_hook.trampoline orelse return;
    const original: InstanceVoidMethod = @ptrCast(trampoline);
    original(instance, method_info);
    runMainThreadMaskWork();
}

fn patchThread(_: ?*anyopaque) callconv(.winapi) DWORD {
    const targets = resolvePatchTargets() orelse return 0;
    g_force_clear_method = targets.force_clear;
    g_mask_targets = targets.mask;
    if (!installJumpHook(&g_camera_hook, @ptrFromInt(targets.evaluate.address), @intFromPtr(&cameraEvaluateHook))) return 0;
    var alpha_hook_installed = false;
    if (targets.set_entity_dither) |method| {
        if (method.address != 0) {
            alpha_hook_installed = installJumpHook(&g_entity_dither_hook, @ptrFromInt(method.address), @intFromPtr(&setEntityDitherHook));
        }
    }
    var sync_hook_installed = false;
    if (targets.execute_tasks) |method| {
        if (method.address != 0) {
            sync_hook_installed = installJumpHook(&g_execute_tasks_hook, @ptrFromInt(method.address), @intFromPtr(&unityExecuteTasksHook));
        }
    }
    if (!sync_hook_installed) {
        if (targets.sync_exec) |method| {
            if (method.address != 0) {
                sync_hook_installed = installJumpHook(&g_sync_exec_hook, @ptrFromInt(method.address), @intFromPtr(&unitySynchronizationExecHook));
            }
        }
    }

    showToast(if (alpha_hook_installed) "Uncensor: ON" else "Legacy uncensor: ON");
    var was_combo_down = altDown() and keyDown(VK_F12);
    var toast_elapsed: DWORD = 0;
    while (true) {
        Sleep(POLL);
        toast_elapsed +%= POLL;
        if (toast_elapsed >= 50) {
            toast_elapsed = 0;
            if (g_toast_ms_remaining > 50) {
                g_toast_ms_remaining -= 50;
            } else {
                g_toast_ms_remaining = 0;
            }
            drawToast();
        }

        const combo_down = altDown() and keyDown(VK_F12);
        if (hotkeyWindowActive() and combo_down and !was_combo_down) {
            const enabled = @atomicLoad(bool, &g_enabled, .acquire);
            const next_enabled = !enabled;
            @atomicStore(bool, &g_enabled, next_enabled, .release);
            showToast(if (next_enabled) "Uncensor: ON" else "Uncensor: OFF");
        }
        was_combo_down = combo_down;
    }

    return 0;
}

pub export fn DllMain(hInstance: HINSTANCE, ul_reason_for_call: DWORD, _: ?LPVOID) callconv(.winapi) BOOL {
    if (ul_reason_for_call == DLL_PROCESS_ATTACH) {
        g_dll_instance = hInstance;
        _ = DisableThreadLibraryCalls(@ptrCast(hInstance));
        if (CreateThread(null, 0, &patchThread, null, 0, null)) |thread| {
            _ = CloseHandle(thread);
        }
    }
    return winBool(true);
}
