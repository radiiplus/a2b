asm = nasm
out = .artifacts
source = src/main.asm src/tape/validate.asm src/lower/lower.asm src/alloc/scan.asm src/alloc/copy.asm src/select/x86.asm src/select/arm.asm src/layout/layout.asm src/emit/x86.asm src/emit/arm.asm src/build/elf.asm src/system/linux.asm src/contract/check.asm

all: $(out)/compiler

$(out)/compiler: $(source)
	mkdir -p $(out)
	$(asm) -f bin src/main.asm -o $@
	chmod +x $@

test: all
	sh test/run

heavy: all
	python3 test/heavy/fuzz.py

bench: all
	sh bench/run

clean:
	rm -rf $(out)

.PHONY: all test heavy bench clean
