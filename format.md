# Fbin version 1 format

This is the authoritative description of the `.fbin` file read by A2B. Fields are little-endian. Tables are densely packed and appear in this order: records, blocks, regions, constants, proofs, transfers. The header offsets must describe exactly those non-overlapping tables, with no trailing bytes.

## Header

The header is 64 bytes.

| Offset | Width | Field | Version 1 rule |
|---:|---:|---|---|
| 0 | 4 | magic | ASCII `TAPE` |
| 4 | 2 | version | `1` |
| 6 | 2 | endian | `1` for little-endian |
| 8 | 4 | record count | 1–32 |
| 12 | 4 | block count | exactly 1 for accepted programs |
| 16 | 4 | region count | 0 or 1 |
| 20 | 4 | constant count | at least 1 |
| 24 | 4 | proof count | zero for accepted programs |
| 28 | 4 | transfer count | zero for accepted programs |
| 32 | 4 | record table offset | `64` |
| 36 | 4 | block table offset | immediately after records |
| 40 | 4 | region table offset | immediately after blocks |
| 44 | 4 | constant table offset | immediately after regions |
| 48 | 4 | proof table offset | immediately after constants |
| 52 | 4 | transfer table offset | immediately after proofs |
| 56 | 4 | flags | bit 0 selects target: 0 x86-64, 1 AArch64; other bits zero |
| 60 | 4 | reserved | zero |

The target flag is a compiler-driver input encoded in the tape for this version. Therefore compiling for both targets requires two tapes that differ only in bit 0 of flags. Moving target selection to a compiler option requires a later CLI/format change.

## Records and operands

Each operation record is 64 bytes: operation and flags (2 bytes each), block id (4), then destination, source 1, and source 2 operands (16 bytes each), followed by a 4-byte auxiliary field and a 4-byte certificate field. Operand layout is kind, type, width, flags (one byte each), then value id/index, region id, and lifetime id (four bytes each).

Current operation ids are: `1 const`, `2 mov`, `3 add`, `4 sub`, `5 and`, `6 or`, `7 xor`, `13 load`, `14 store`, `18 ret`, and `22 unsigned remainder`. Other numbered operations are outside the accepted program domain. Arithmetic is unsigned bit-vector arithmetic at 64 bits and wraps modulo 2^64. `const` and `mov` normalize to their declared width and signedness. Native arithmetic sources must be value operands; introduce constants with `const` or `mov`. Remainder is folded by the compiler, accepts unsigned 64-bit values, and rejects a zero divisor as an invalid program.

Operand kinds are 0 null, 1 value, 2 constant, 3 memory, 4 reference, 5 block, and 6 status. Integer widths are 1, 2, 4, or 8 bytes. Value id 0 is reserved. Constant table index 0 contains zero; nonzero indices must be within the table. Current accepted integer values are signed or unsigned, with normalization applied by `const` and `mov`; signed narrow loads sign-extend and unsigned narrow loads zero-extend.

## Blocks, regions, proofs, and transfers

Block records are 32 bytes: id, record start, record length, two successors, transfer start, transfer count, flags (all 4 bytes). Version 1 accepts exactly one block with id 1, all records in that block, no successors, and entry/function/exit flags set. The header has no entry-block field. This is an explicit v1 restriction; no reserved field is repurposed as an entry id.

Region records are 32 bytes: id, size, base, permissions, policy, lifetime, flags. The accepted program has at most one static data region, id 2, up to 256 bytes. Loads and stores are folded during compilation against zero-initialized bytes; generated programs do not perform these memory operations at runtime. The complete access interval must fit the region.

Proof records are 32 bytes. Their `id` fields must be unique, but an operation certificate currently denotes a **one-based proof table position**, not the proof record id. Proof tables and nonzero certificates are validated structurally and then rejected by the accepted-program shape check. Proof certificates are not a usable compiler optimization interface in v1.

Transfer records are 24 bytes: source block, destination block, destination value, source value, temporary slot, and flags. Each block's transfer start/count covers a contiguous range in the transfer table, and a transfer's source block must own its table position; its destination must be a declared successor. Source/destination references and successor relationships are validated, but nonzero transfer tables are rejected by the accepted-program shape check. Block parameters and the standalone parallel-copy resolver are not integrated into compiled programs.

## Failure classes

| Compiler status | Meaning |
|---:|---|
| 0 | compilation succeeded |
| 2 | missing command-line argument |
| 3 | input/output I/O failure |
| 4 | malformed `.fbin` structure |
| 5 | internal compiler contract failure |
| 6 | structurally valid but unsupported operation or program shape |
| 7 | invalid program semantics, including undefined values, duplicate definitions, zero remainder divisor, and folded access outside the region |

Diagnostics are `invalid tape`, `unsupported tape`, or `invalid program` on standard error for statuses 4, 6, and 7 respectively.

## Runtime and calling convention boundary

The generated entry body has a private, single-entry convention: the Linux startup stub calls it, it returns the low status value in `RAX` on x86-64 or `X0` on AArch64, and the stub exits the process. The body does not make generated or external calls. The x86 allocator uses `RAX`, `RCX`, `RDX`, and `RBX`; `RBX` is callee-saved under System V AMD64, so this private convention must not be treated as a platform function ABI. AArch64 uses `X9`–`X12`, which are caller-saved. Calls require an explicit ABI and preservation design before they are added.

## Implementation boundary

The current compiler has a shadow evaluation pass and also emits runtime arithmetic instructions. Shadow evaluation validates values and folds the restricted memory and remainder operations. It does not mean that generated arithmetic is evaluated only at compile time. The implementation accepts one straight-line block; it has no general control flow, runtime memory, general calls, spills, or cross-block liveness.
