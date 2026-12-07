const std = @import("std");
const Io = std.Io;

const FunctionResultError = error{LineNotFound};

fn GetOsName(io: Io, fileBuffer: []u8) ![]const u8 {
    const file = try std.Io.Dir.cwd().openFile(io, "/etc/os-release", .{});
    defer file.close(io);

    var fileReader = file.reader(io, fileBuffer);

    while (try fileReader.interface.takeDelimiter('\n')) |line| {
        if (std.mem.startsWith(u8, line, "PRETTY_NAME=")) {
            return std.mem.trim(u8, line[std.mem.indexOfScalar(u8, line, '=').? + 1 .. line.len], "\"");
        }
    }
    return FunctionResultError.LineNotFound;
}

fn GetCpuName(io: Io, fileBuffer: []u8) ![]const u8 {
    const file = try std.Io.Dir.cwd().openFile(io, "/proc/cpuinfo", .{});
    defer file.close(io);

    var fileReader = file.reader(io, fileBuffer);

    while (try fileReader.interface.takeDelimiter('\n')) |line| {
        if (std.mem.startsWith(u8, line, "model name")) {
            return line[std.mem.indexOfScalar(u8, line, ':').? + 2 .. line.len];
        }
    }
    return FunctionResultError.LineNotFound;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    var osFileBuffer: [1024]u8 = undefined;
    const osName = GetOsName(io, &osFileBuffer) catch "unknown";
    var cpuFileBuffer: [1024]u8 = undefined;
    const cpuName = GetCpuName(io, &cpuFileBuffer) catch "unknown";

    // Outputs
    try stdout_writer.print("OS: {s}\n", .{osName});
    try stdout_writer.print("CPU: {s}\n", .{cpuName});

    try stdout_writer.flush();
}
