# Changelog

## 2026-12-04

- Added the assembly walking skeleton for a `const 0; ret value` tape.
- Added static Linux x86-64 ELF output with a runtime call-and-exit stub.
- Added fast tape validation cases for malformed headers and table ranges.
- Hardened tape validation for canonical tables, block ownership, operands, regions, lifetimes, unsafe flags, transfer spans, and proofs.
- Added a constant-only single-block lowering slice for integer moves and arithmetic/bitwise operations.
- Added a fast lowering tape that executes through the generated ELF and checks the returned status.
- Added one-block four-register linear scan and native x86-64 arithmetic selection.
- Made straight-line body size dynamic and checked predicted bytes against emitted bytes.
- Added bounded compile-time load/store folding with access-interval rejection and a zero-divisor `urem` regression.
- Added independent ELF header and load-segment verification, and corrected no-section-table metadata.
- Added an experimental straight-line AArch64 selector, emitter, ELF machine id, Linux exit stub, and optional QEMU execution checks.
- Added a tested parallel-copy resolver for swaps and cycles; tape transfer integration remains pending.
- Added a separate benchmark runner and deterministic heavy property runner for the supported arithmetic and folded-memory domain.
- Fixed narrow integer normalization, including the 32-bit mask shift and signed extension for constants and moves.
- Made x86-64 and AArch64 immediate selection use lowered normalized values.
- Restricted native arithmetic sources to allocated values and reject direct constant operands consistently.
- Added width-four folded-offset, signed narrow offset, and direct arithmetic-constant regressions.
- Added an authoritative `.fbin` version 1 specification, including its single-block, proof, transfer, target-selection, and private-entry-convention limits.
- Classified invalid program semantics separately from malformed input and unsupported programs.
- Retry interrupted input reads and output writes; remove incomplete output after a write failure.
- Added allocator four-register/fifth-value pressure cases, narrow signed-load behavior checks, and independent `readelf` checks when available.
