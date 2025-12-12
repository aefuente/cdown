const std = @import("std");
const posix = std.posix;
const path = std.fs.path;
const assert = std.debug.assert;
const file = std.fs.File;

fn isTorrent(file_name: [:0]const u8) bool {
    const len = file_name.len;
    if (len < 8) {return false;}
    if (file_name[len-1] != 't') return false;
    if (file_name[len-2] != 'n') return false;
    if (file_name[len-3] != 'e') return false;
    if (file_name[len-4] != 'r') return false;
    if (file_name[len-5] != 'r') return false;
    if (file_name[len-6] != 'o') return false;
    if (file_name[len-7] != 't') return false;
    if (file_name[len-8] != '.') return false;
    return true;
}

pub fn main() !void {
    var debug_allocator: std.heap.DebugAllocator(.{}) = .init;
    defer assert(debug_allocator.deinit() == .ok);
    const gpa = debug_allocator.allocator();

    const c_home = posix.getenv("HOME") orelse return error.NoHomeDirectory;
    const home = c_home[0..c_home.len];

    const downloads_path = try path.join(gpa, &[_][]const u8{home, "Downloads"});
    defer gpa.free(downloads_path);
    
    var downloads_dir = try std.fs.openDirAbsolute(downloads_path, .{.iterate = true});
    defer downloads_dir.close();

    var walker = try downloads_dir.walk(gpa);
    defer walker.deinit();

    while (walker.next()) |entry| {
        if (entry == null) {
            break;
        }

        const f = entry.?;

        if (f.kind == file.Kind.directory) {continue;}

        if (! isTorrent(f.basename)) { continue;}

        const file_path = try path.join(gpa, &[_][]const u8{downloads_path, f.path});
        defer gpa.free(file_path);
        try std.fs.deleteFileAbsolute(file_path);
        std.log.info("deleting torrent file {s}", .{file_path});

    }else |err | {
        return err;
    }
}
