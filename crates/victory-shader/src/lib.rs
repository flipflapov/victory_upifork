//! Xbox Series shaders to host shaders.
//!
//! An Xbox Series shader is a standard DXBC container ([`dxbc`]). Its `DXIL`
//! part ([`dxil`]) may carry Xbox additions around the LLVM bitcode: an
//! `XDAT` table before it indexing blobs after it, among them `xbop`
//! (compiler options) and the zlib-compressed GFX10 code. The bitcode may use
//! console-only intrinsics, so the GFX10 code is translated in general.

pub mod bvh;
pub mod dxbc;
pub mod dxil;
pub mod emit;
pub mod gfx10;
pub mod io;
pub mod ir;
pub mod native;
pub mod resource;
pub mod spill;
pub mod structure;

/// The version of what the translator makes, part of the key of every
/// cached translation (`victory-gpu`'s `shader_cache`): **bump it with any
/// change that changes the translation of a shader** (its DXIL or what the
/// host binds for it). Changes that do not (speed, diagnostics, tests,
/// shaders that did not translate before) leave it, and every shader
/// translated before is kept across the rebuild. `victory shaders`
/// translates again what an earlier build of the translator cached and says
/// how many came out different: if any did, the bump was due.
/// 2: a program's constant table starts after its instructions (upstream
/// VIctory #2143), denormal operands of `v_mul_legacy_f32`, dword 0 of root
/// constants traced as a value.
/// 3: a mask's lane bit by console lane in halves mode (lanes 32-63 of a
/// console wave64 program in two host waves of 32 took the low dword's
/// bits), `v_div_fixup` resolves zero and infinity operands before a NaN
/// quotient (both from trustno1-coder/VIctory-NVIDIA).
/// 4: RDNA2 backward lane permutes kept inside each 32-lane half, zeros for
/// unused image-query extents and inactive swizzle sources (DoubleGhosty/
/// cool_fox), symbolic lane provenance in whole-wave sections (edsuuu/
/// VI-BR-PORT, from VIctory-NVIDIA).
/// 5: reads and writes through a raw twin add the bytes the twin begins before
/// its view (bits 24..27 of the slot's stride word, ProjectLeonida/mandy
/// 1bb188cf5): such twins were left null on NVIDIA, and the trees' culling
/// read zeros through them.
pub const TRANSLATOR_VERSION: u32 = 5;

pub use dxbc::{Container, FourCC, Part};
pub use dxil::{DxilProgram, ShaderKind, XboxExtras};
pub use native::{
    HwStage, NativeProgram, ResourceType, RootParam, RootType, UsedResource, native_programs,
};

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum ShaderError {
    #[error("not a DXBC container")]
    NotDxbc,
    #[error("malformed shader: {0}")]
    Malformed(&'static str),
    #[error("GFX10 code at {offset:#x}: {reason}")]
    Isa { offset: usize, reason: &'static str },
    /// Valid code the translator cannot handle yet: an opcode name or a construct.
    #[error("GFX10 code at {offset:#x}: {what} is not supported")]
    Unsupported { offset: usize, what: &'static str },
}
