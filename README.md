# A2B

A2B is an assembly-written compiler for a compact binary tape format. It validates a tape, lowers its single entry block, selects x86-64 or AArch64 instructions, checks the planned output size, and writes a static Linux ELF64 executable without an external linker.

## Requirements

Build and run on Linux x86-64 or WSL Ubuntu with NASM and GNU make. Python 3 and `qemu-aarch64` are required for the heavy cross-target checks.

## Build

```sh
make
```

The compiler is written to `.artifacts/compiler`. Generated tapes, executables, emulator traces, and benchmark inputs stay in `.artifacts/`. The output directory is ignored by Git. Remove it with:

```sh
make clean
```

## Use the compiler

The command takes an input tape and an output executable:

```sh
.artifacts/compiler input.fbin output.elf
```

The output file is a static, fixed-address Linux ELF64 executable. Its target architecture comes from bit 0 in the tape header flags: zero selects x86-64 and one selects AArch64.

### Compile a sample tape

The fast tape fixture contains a program that returns zero. Assemble it, compile it, and run it:

```sh
nasm -f bin test/fast/tape.asm -o .artifacts/sample.fbin
.artifacts/compiler .artifacts/sample.fbin .artifacts/sample.elf
.artifacts/sample.elf
```

The process exits with status `0`. NASM fixtures for arithmetic and folded memory are in `test/fast/lower.asm` and `test/integration/memory.asm`.

To build and run the AArch64 version of the same fixture under QEMU:

```sh
nasm -Darm -f bin test/fast/tape.asm -o .artifacts/arm.fbin
.artifacts/compiler .artifacts/arm.fbin .artifacts/arm.elf
qemu-aarch64 .artifacts/arm.elf
```

### Current program behavior

The current compiler accepts one straight-line entry block with integer `const`, `mov`, `add`, `sub`, `and`, `or`, `xor`, unsigned constant-folded `urem`, `load`, `store`, and `ret` operations. `add`, `sub`, and bitwise operations execute in the generated program; lowering also evaluates shadow values to validate the program and fold the restricted memory and remainder operations. Integer values are normalized to their declared width: unsigned values are zero-extended and signed values are sign-extended. Stores write the low bytes selected by their width. Arithmetic uses 64-bit values and wraps modulo 2^64; native `add`, `sub`, and bitwise operations take value operands, while constants can be supplied through `const` or `mov`. The allocator has four registers and rejects programs that exceed its current allocation domain.

Memory operations are folded during compilation for constant offsets into a zero-initialized region of up to 256 bytes. The compiler checks the complete access interval before reading or writing its internal region. The generated program returns the tape entry’s result through the Linux process exit status.

The `.fbin` input is binary, little-endian, version 1, with a 64-byte header. It contains counts and offsets for dense tables of operation records, blocks, regions, constants, proofs, and transfers. See [the fbin format](format.md) for the accepted subset, field layouts, numeric semantics, and failure classes. NASM fixtures in `test/` show how to construct accepted inputs.

## Verification and measurements

Run the fast compiler and executable checks with:

```sh
make test
```

Run deterministic arithmetic and folded-memory properties on both targets with:

```sh
make heavy
```

Run separate compile-time, process-runtime, and executable-size measurements with:

```sh
make bench
```

See [benchmark results](bench/result.md) for the recorded sample and its measurement scope. The test and benchmark runners write generated files under `.artifacts/`.

## Compiler exit statuses

| Status | Meaning |
|---:|---|
| 0 | compilation succeeded |
| 2 | input or output argument missing |
| 3 | file I/O failed |
| 4 | tape is invalid |
| 5 | internal contract check failed |
| 6 | tape uses an operation or shape outside the compiler’s accepted domain |
| 7 | structurally valid tape describes an invalid program |

Malformed tapes print `invalid tape`; unsupported programs print `unsupported tape`; semantic failures print `invalid program`, all to standard error.
