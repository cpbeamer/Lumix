//! Build logic for Lumix. A single "build.zig" file became far too complex
//! and spaghetti, so this package extracts the build logic into smaller,
//! more manageable pieces.

pub const gtk = @import("gtk.zig");
pub const Config = @import("Config.zig");
pub const GitVersion = @import("GitVersion.zig");

// Artifacts
pub const LumixBench = @import("LumixBench.zig");
pub const LumixDist = @import("LumixDist.zig");
pub const LumixDocs = @import("LumixDocs.zig");
pub const LumixExe = @import("LumixExe.zig");
pub const LumixFrameData = @import("LumixFrameData.zig");
pub const LumixLib = @import("LumixLib.zig");
pub const LumixResources = @import("LumixResources.zig");
pub const LumixI18n = @import("LumixI18n.zig");
pub const LumixXcodebuild = @import("LumixXcodebuild.zig");
pub const LumixXCFramework = @import("LumixXCFramework.zig");
pub const LumixWebdata = @import("LumixWebdata.zig");
pub const HelpStrings = @import("HelpStrings.zig");
pub const SharedDeps = @import("SharedDeps.zig");
pub const UnicodeTables = @import("UnicodeTables.zig");

// Steps
pub const LibtoolStep = @import("LibtoolStep.zig");
pub const LipoStep = @import("LipoStep.zig");
pub const MetallibStep = @import("MetallibStep.zig");
pub const XCFrameworkStep = @import("XCFrameworkStep.zig");

// Shell completions
pub const fish_completions = @import("fish_completions.zig").completions;
pub const zsh_completions = @import("zsh_completions.zig").completions;
pub const bash_completions = @import("bash_completions.zig").completions;

// Helpers
pub const requireZig = @import("zig.zig").requireZig;
