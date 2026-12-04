"""Deterministic one-block compiler property runner."""

from pathlib import Path
import random
import shutil
import struct
import subprocess
import sys


seed = 0xA2B2026
limit = (1 << 64) - 1
total = 24
ops = ("mov", "add", "sub", "and", "or", "xor", "urem")
codes = {"mov": 2, "add": 3, "sub": 4, "and": 5, "or": 6, "xor": 7, "urem": 22}


def word(kind, typ, width, ident, region=0, life=0):
    return struct.pack("<BBBBIII", kind, typ, width, 0, ident, region, life)


def record(code, dst=None, left=None, right=None):
    null = word(0, 0, 0, 0)
    return (
        struct.pack("<HHI", code, 0, 1)
        + (dst if dst is not None else null)
        + (left if left is not None else null)
        + (right if right is not None else null)
        + struct.pack("<II", 0, 0)
    )


def tape(records, consts, arch, size=0):
    data = b"".join(records)
    recs = len(records)
    block = 64 + len(data)
    region = block + 32
    const = region + (32 if size else 0)
    proof = const + len(consts) * 8
    trans = proof
    flags = 1 if arch == "arm" else 0
    vals = (
        recs,
        1,
        1 if size else 0,
        len(consts),
        0,
        0,
        64,
        block,
        region,
        const,
        proof,
        trans,
        flags,
        0,
    )
    head = struct.pack("<4sHH14I", b"TAPE", 1, 1, *vals)
    body = struct.pack("<8I", 1, 0, recs, 0, 0, 0, 0, 11)
    if size:
        body += struct.pack("<IIQIIII", 2, size, 0, 3, 0, 1, 0)
    body += b"".join(struct.pack("<Q", item & limit) for item in consts)
    result = head + data + body
    if len(result) != proof:
        raise ValueError("tape layout mismatch")
    return result


def layout(data):
    counts = struct.unpack_from("<6I", data, 8)
    offsets = struct.unpack_from("<6I", data, 32)
    sizes = (64, 32, 32, 8, 32, 24)
    cursor = 64
    for count, width, offset in zip(counts, sizes, offsets):
        if offset != cursor:
            return False
        cursor += count * width
    return cursor == len(data)


def arithmetic(rng):
    first = rng.getrandbits(64)
    second = rng.getrandbits(64) or 1
    consts = [0, first, second]
    vals = {1: first, 2: second}
    records = [
        record(1, word(1, 2, 8, 1), word(2, 2, 8, 1)),
        record(1, word(1, 2, 8, 2), word(2, 2, 8, 2)),
    ]
    current = 2
    order = list(ops)
    rng.shuffle(order)
    for step, name in enumerate(order):
        dest = step + 3
        left = current
        right = 2 if name == "urem" else rng.choice((1, 2))
        if name == "mov":
            out = vals[left]
            records.append(record(2, word(1, 2, 8, dest), word(1, 2, 8, left)))
        else:
            one = vals[left]
            two = vals[right]
            if name == "add":
                out = (one + two) & limit
            elif name == "sub":
                out = (one - two) & limit
            elif name == "and":
                out = one & two
            elif name == "or":
                out = one | two
            elif name == "xor":
                out = one ^ two
            else:
                out = one % two
            records.append(
                record(
                    codes[name],
                    word(1, 2, 8, dest),
                    word(1, 2, 8, left),
                    word(1, 2, 8, right),
                )
            )
        vals[dest] = out & limit
        current = dest
    records.append(record(18, left=word(1, 2, 8, current)))
    return tape(records, consts, "x86"), vals[current] & 0xFF


def memory(rng, arch, width, safe):
    size = 16
    if safe:
        offset = size - width if rng.randrange(2) else rng.randrange(size - width + 1)
    else:
        offset = size - width + 1
    stored = rng.getrandbits(64)
    consts = [0, offset, stored]
    loc = word(3, 2, width, 1, 2, 1)
    val = word(1, 2, width, 2)
    records = [
        record(1, word(1, 2, 8, 1), word(2, 2, 8, 1)),
        record(1, word(1, 2, 8, 2), word(2, 2, 8, 2)),
        record(14, left=loc, right=val),
        record(13, word(1, 2, width, 3), loc),
        record(18, left=word(1, 2, width, 3)),
    ]
    return tape(records, consts, arch, size), stored & ((1 << (width * 8)) - 1)


def twin(data):
    other = bytearray(data)
    struct.pack_into("<I", other, 56, 1)
    other = bytes(other)
    left = bytearray(data)
    right = bytearray(other)
    left[56:60] = b"\0\0\0\0"
    right[56:60] = b"\0\0\0\0"
    assert left == right, "target tape differs outside flags"
    assert struct.unpack_from("<I", data, 56)[0] == 0, "x86 target flag"
    assert struct.unpack_from("<I", other, 56)[0] == 1, "ARM target flag"
    assert layout(data) and layout(other), "tape table layout"
    return other


def reject(message):
    print("FAIL " + message, file=sys.stderr)
    raise SystemExit(1)


def compile(root, comp, path, out, data, arch):
    path.write_bytes(data)
    out.unlink(missing_ok=True)
    run = subprocess.run([str(comp), str(path), str(out)], cwd=root, capture_output=True)
    if run.returncode != 0:
        reject("compile " + path.name + " status=" + str(run.returncode) + " stderr=" + run.stderr.decode(errors="replace"))
    if not out.is_file():
        reject("missing output " + out.name)
    data = out.read_bytes()
    machine = struct.unpack_from("<H", data, 18)[0]
    want = 183 if arch == "arm" else 62
    kind = struct.unpack_from("<H", data, 16)[0]
    entry = struct.unpack_from("<Q", data, 24)[0]
    phoff = struct.unpack_from("<Q", data, 32)[0]
    head = struct.unpack_from("<HHH", data, 52)
    part = struct.unpack_from("<IIQQQQQQ", data, 64)
    if data[:6] != b"\x7fELF\x02\x01" or machine != want or kind != 2:
        reject("elf target " + out.name)
    if len(data) > 1024 or phoff != 64 or head != (64, 56, 1):
        reject("elf header " + out.name)
    if entry != 0x400000 + 120 or part != (1, 5, 0, 0x400000, 0x400000, len(data), len(data), 4096):
        reject("elf segment " + out.name)


def execute(root, out, arch, want, qemu):
    if arch == "arm":
        args = [qemu, str(out)]
    else:
        args = [str(out)]
    run = subprocess.run(args, cwd=root, capture_output=True)
    if run.returncode != want:
        reject(out.name + " expected=" + str(want) + " actual=" + str(run.returncode))


def main():
    root = Path.cwd()
    comp = root / ".artifacts" / "compiler"
    if not comp.is_file():
        reject("build compiler first with make")
    qemu = shutil.which("qemu-aarch64")
    if qemu is None:
        reject("qemu-aarch64 is required for ARM execution")
    dest = root / ".artifacts" / "fuzz"
    dest.mkdir(parents=True, exist_ok=True)
    rng = random.Random(seed)
    targets = ("x86", "arm")
    done = 0
    for case in range(total):
        data, want = arithmetic(rng)
        other = twin(data)
        for arch, tapeout in (("x86", data), ("arm", other)):
            path = dest / ("math." + str(case).zfill(3) + "." + arch + ".fbin")
            out = path.with_suffix(".elf")
            compile(root, comp, path, out, tapeout, arch)
            execute(root, out, arch, want, qemu)
            done += 1
    print("PASS math.oracle cases=" + str(total) + " targets=2 executions=" + str(done))

    good = 0
    bad = 0
    for width in (1, 2, 4, 8):
        data, want = memory(rng, "x86", width, True)
        other = twin(data)
        for arch, tapeout in (("x86", data), ("arm", other)):
            path = dest / ("memory." + str(width) + "." + arch + ".fbin")
            out = path.with_suffix(".elf")
            compile(root, comp, path, out, tapeout, arch)
            execute(root, out, arch, want & 0xFF, qemu)
            good += 1

        data, unused = memory(rng, "x86", width, False)
        other = twin(data)
        for arch, tapeout in (("x86", data), ("arm", other)):
            path = dest / ("bounds." + str(width) + "." + arch + ".fbin")
            out = path.with_suffix(".elf")
            path.write_bytes(tapeout)
            out.unlink(missing_ok=True)
            run = subprocess.run([str(comp), str(path), str(out)], cwd=root, capture_output=True)
            if run.returncode != 4 or out.exists() or run.stderr != b"invalid tape\n":
                reject("bounds accepted " + path.name)
            bad += 1
    print("PASS memory.oracle valid=" + str(good) + " targets=2")
    print("PASS bounds.reject cases=" + str(bad) + " targets=2")


main()
