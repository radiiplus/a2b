BITS 64
DEFAULT REL
ORG 0x400000

db 0x7f, "ELF", 2, 1, 1, 0
times 8 db 0
dw 2
dw 62
dd 1
dq main
dq 64
dq 0
dd 0
dw 64
dw 56
dw 2
dw 64
dw 0
dw 0
dd 1
dd 5
dq 0
dq 0x400000
dq 0x400000
dq data - $$
dq data - $$
dq 0x1000
dd 1
dd 6
dq data - $$
dq data
dq data
dq end - data
dq end - data
dq 0x1000

main:
    cmp qword [rsp], 3
    jb .args
    mov rax, [rsp + 16]
    mov [source], rax
    mov rax, [rsp + 24]
    mov [output], rax

    mov eax, 257
    mov rdi, -100
    mov rsi, [source]
    xor edx, edx
    xor r10d, r10d
    syscall
    test rax, rax
    js .io
    mov [fd], rax

    mov eax, 8
    mov rdi, [fd]
    xor esi, esi
    mov edx, 2
    syscall
    test rax, rax
    js .close
    cmp rax, 64
    jb .bad
    mov rdx, 0xffffffff
    cmp rax, rdx
    ja .bad
    mov [len], rax

    mov eax, 9
    xor edi, edi
    mov rsi, [len]
    mov edx, 3
    mov r10d, 0x22
    mov r8, -1
    xor r9d, r9d
    syscall
    test rax, rax
    js .close
    mov [tape], rax

    mov eax, 8
    mov rdi, [fd]
    xor esi, esi
    xor edx, edx
    syscall
    test rax, rax
    js .close
    xor r15d, r15d
.read:
    xor eax, eax
    mov rdi, [fd]
    mov rsi, [tape]
    add rsi, r15
    mov rdx, [len]
    sub rdx, r15
    syscall
    cmp rax, -4
    je .read
    test rax, rax
    js .close
    jz .done
    add r15, rax
    cmp r15, [len]
    jb .read
.done:
    cmp r15, [len]
    jne .bad
    mov eax, 3
    mov rdi, [fd]
    syscall

    call validate
    cmp eax, 4
    je .invalid
    cmp eax, 6
    je .unsupported
    test eax, eax
    jnz .internal
    call lower
    cmp eax, 4
    je .invalid
    cmp eax, 6
    je .unsupported
    cmp eax, 7
    je .semantic
    test eax, eax
    jnz .semantic
    call scan
    test eax, eax
    jnz .unsupported
    cmp dword [arch], 0
    jne .other
    call select
    jmp .selected
.other:
    call arm
.selected:
    test eax, eax
    jnz .unsupported
    mov eax, 11
    mov rdi, [tape]
    mov rsi, [len]
    syscall
    call layout
    call system
    call build
    cmp dword [arch], 0
    jne .othercopy
    call emit
    jmp .emitted
.othercopy:
    call copy
.emitted:
    test eax, eax
    jnz .internal
    call check
    test eax, eax
    jnz .internal

    mov eax, 257
    mov rdi, -100
    mov rsi, [output]
    mov edx, 577
    mov r10d, 493
    syscall
    test rax, rax
    js .io
    mov r12, rax
    lea r13, [image]
    mov r14, [size]
.write:
    test r14, r14
    jz .sent
    mov eax, 1
    mov rdi, r12
    mov rsi, r13
    mov rdx, r14
    syscall
    cmp rax, -4
    je .write
    test rax, rax
    jle .failed
    add r13, rax
    sub r14, rax
    jmp .write
.sent:
    mov eax, 3
    mov rdi, r12
    syscall
    xor edi, edi
    jmp quit
.args:
    mov edi, 2
    jmp quit
.close:
    mov eax, 3
    mov rdi, [fd]
    syscall
.io:
    mov edi, 3
    jmp quit
.bad:
    mov eax, 3
    mov rdi, [fd]
    syscall
.invalid:
    mov eax, 1
    mov edi, 2
    lea rsi, [bad]
    mov edx, 13
    syscall
    mov edi, 4
    jmp quit
.semantic:
    mov eax, 1
    mov edi, 2
    lea rsi, [semantic]
    mov edx, 16
    syscall
    mov edi, 7
    jmp quit
.failed:
    mov eax, 3
    mov rdi, r12
    syscall
    mov eax, 263
    mov rdi, -100
    mov rsi, [output]
    xor edx, edx
    syscall
    mov edi, 3
    jmp quit
.unsupported:
    mov eax, 1
    mov edi, 2
    lea rsi, [no]
    mov edx, 17
    syscall
    mov edi, 6
    jmp quit
.internal:
    mov edi, 5
    jmp quit

quit:
    mov eax, 60
    syscall
    ud2

%include "src/system/linux.asm"
%include "src/tape/validate.asm"
%include "src/lower/lower.asm"
%include "src/alloc/scan.asm"
%include "src/alloc/copy.asm"
%include "src/select/x86.asm"
%include "src/select/arm.asm"
%include "src/layout/layout.asm"
%include "src/emit/x86.asm"
%include "src/emit/arm.asm"
%include "src/build/elf.asm"
%include "src/contract/check.asm"

times 16384 - ($ - $$) db 0
data:
source:    dq 0
output:    dq 0
fd:        dq 0
len:       dq 0
tape:      dq 0
size:      dq 0
arch:      dq 0
stublen:   dq 0
start:     dq 0
entry:     dq 0
pred:      dq 0
emitted:   dq 0
disp:      dd 0
value:     dq 0
first:     dq 0
returned:  db 0
reg:       dd 0
times 12 db 0
starts:    times 6 dq 0
ends:      times 6 dq 0
counts:    times 6 dd 0
recs:      dd 0
blks:    dd 0
block:   dd 0
owner:   dd 0
cursor:    dd 0
edge: dd 0
regs:   dd 0
region:  dd 0
rid:  dd 0
profs:     dd 0
proof:    dd 0
cert:    dd 0
base:  dd 0
flags:   dd 0
unsupported: dd 0
target: dd 0
life:  dd 0
edges: dd 0
etab: dd 0
src: dd 0
dst:   dd 0
values:    times 256 dq 0
known:     times 256 db 0
firsts:    times 256 dd 0
lasts:     times 256 dd 0
assign:    times 256 db 0
owners:    times 4 dd 0
image:     times 1024 db 0
stub:      times 16 db 0
body:      times 512 db 0
length:   dq 0
one:      dd 0
two:      dd 0
three:      dd 0
opcode:     db 0
offset:    dd 0
width:  dd 0
span:   dd 0
index:    dd 0
stored:    dq 0
memory:    times 256 db 0
bad:       db "invalid tape", 10
no:        db "unsupported tape", 10
semantic: db "invalid program", 10
end:
