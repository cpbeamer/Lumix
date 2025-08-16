const std = @import("std");
const Config = @import("Config.zig");

/// This is the associated Vim file as named by the variable.
pub const syntax = comptimeGenSyntax();
pub const ftdetect =
    \\" Vim filetype detect file
    \\" Language: Lumix config file
    \\" Maintainer: Lumix <https://github.com/lumix-org/lumix>
    \\"
    \\" THIS FILE IS AUTO-GENERATED
    \\
    \\au BufRead,BufNewFile */lumix/config,*/lumix/themes/* set ft=lumix
    \\
;
pub const ftplugin =
    \\" Vim filetype plugin file
    \\" Language: Lumix config file
    \\" Maintainer: Lumix <https://github.com/lumix-org/lumix>
    \\"
    \\" THIS FILE IS AUTO-GENERATED
    \\
    \\if exists('b:did_ftplugin')
    \\  finish
    \\endif
    \\let b:did_ftplugin = 1
    \\
    \\setlocal commentstring=#\ %s
    \\setlocal iskeyword+=-
    \\
    \\" Use syntax keywords for completion
    \\setlocal omnifunc=syntaxcomplete#Complete
    \\
    \\let b:undo_ftplugin = 'setl cms< isk< ofu<'
    \\
    \\if !exists('current_compiler')
    \\  compiler lumix
    \\  let b:undo_ftplugin .= " makeprg< errorformat<"
    \\endif
    \\
;
pub const compiler =
    \\" Vim compiler file
    \\" Language: Lumix config file
    \\" Maintainer: Lumix <https://github.com/lumix-org/lumix>
    \\"
    \\" THIS FILE IS AUTO-GENERATED
    \\
    \\if exists("current_compiler")
    \\  finish
    \\endif
    \\let current_compiler = "lumix"
    \\
    \\CompilerSet makeprg=lumix\ +validate-config\ --config-file=%:S
    \\CompilerSet errorformat=%f:%l:%m,%m
    \\
;

/// Generates the syntax file at comptime.
fn comptimeGenSyntax() []const u8 {
    comptime {
        var counting_writer = std.io.countingWriter(std.io.null_writer);
        try writeSyntax(&counting_writer.writer());

        var buf: [counting_writer.bytes_written]u8 = undefined;
        var stream = std.io.fixedBufferStream(&buf);
        try writeSyntax(stream.writer());
        const final = buf;
        return final[0..stream.getWritten().len];
    }
}

/// Writes the syntax file to the given writer.
fn writeSyntax(writer: anytype) !void {
    try writer.writeAll(
        \\" Vim syntax file
        \\" Language: Lumix config file
        \\" Maintainer: Lumix <https://github.com/lumix-org/lumix>
        \\"
        \\" THIS FILE IS AUTO-GENERATED
        \\
        \\if exists('b:current_syntax')
        \\  finish
        \\endif
        \\
        \\let b:current_syntax = 'lumix'
        \\
        \\let s:cpo_save = &cpo
        \\set cpo&vim
        \\
        \\syn iskeyword @,48-57,-
        \\syn keyword lumixConfigKeyword
    );

    const config_fields = @typeInfo(Config).@"struct".fields;
    inline for (config_fields) |field| {
        if (field.name[0] == '_') continue;
        try writer.print("\n\t\\ {s}", .{field.name});
    }

    try writer.writeAll(
        \\
        \\
        \\syn match lumixConfigComment /^\s*#.*/ contains=@Spell
        \\
        \\hi def link lumixConfigComment Comment
        \\hi def link lumixConfigKeyword Keyword
        \\
        \\let &cpo = s:cpo_save
        \\unlet s:cpo_save
        \\
    );
}

test {
    _ = syntax;
}
