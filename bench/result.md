# Benchmark results

## Recorded run

Run `make bench` on 2026-12-04 in WSL Ubuntu-22.04 on an x86-64 host. The benchmark invoked the compiler 30 separate times on the same `lower` arithmetic `.fbin` input. Each invocation wrote or replaced `.artifacts/bench.elf`; the compile total and average below cover all 30 invocations. It then launched that executable 100 separate times and measured its file size.

| Measurement | Result |
|---|---:|
| Compiler runs | 30 |
| Compile time, total | 765,564,608 ns |
| Compile time, average | 25,518,820 ns |
| Runtime process invocations | 100 |
| Runtime time, total | 1,044,404,645 ns |
| Runtime, average | 10,444,046 ns |
| Executable size | 191 bytes |
| Register pinning | Disabled; not measured |

Compile time includes launching the compiler once per invocation and reading/writing files from the WSL workspace. Runtime time includes 100 separate process launches and ELF executions; it is not an isolated function-call time. The values are one-run observations and are not performance thresholds or guarantees.

## Reproduce

```sh
make bench
```

The script writes its `.fbin` input and executable under `.artifacts/`. It checks that every runtime invocation returns the expected status before reporting measurements.
