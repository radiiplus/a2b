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
dw 0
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
    xor edi, edi
    xor esi, esi
    xor edx, edx
    xor ecx, ecx
    xor r8d, r8d
    call resolve
    test eax, eax
    jnz .bad

    lea rdi, [state]
    xor eax, eax
    mov ecx, 8
    rep stosq
    mov qword [state + 8], 10
    mov qword [state + 16], 20
    lea rdi, [swap]
    mov esi, 2
    lea rdx, [out]
    lea rcx, [work]
    mov r8d, 7
    call resolve
    cmp eax, 3
    jne .bad
    lea rdi, [out]
    mov esi, eax
    call apply
    cmp qword [state + 8], 20
    jne .bad
    cmp qword [state + 16], 10
    jne .bad

    lea rdi, [state]
    xor eax, eax
    mov ecx, 8
    rep stosq
    mov qword [state + 8], 10
    mov qword [state + 16], 20
    mov qword [state + 24], 30
    lea rdi, [cycle]
    mov esi, 3
    lea rdx, [out]
    lea rcx, [work]
    mov r8d, 7
    call resolve
    cmp eax, 4
    jne .bad
    lea rdi, [out]
    mov esi, eax
    call apply
    cmp qword [state + 8], 20
    jne .bad
    cmp qword [state + 16], 30
    jne .bad
    cmp qword [state + 24], 10
    jne .bad
    xor edi, edi
    jmp .quit
.bad:
    mov edi, 1
.quit:
    mov eax, 60
    syscall
    ud2

%include "src/alloc/copy.asm"

apply:
    mov r12, rdi
    mov r13d, esi
    xor r14d, r14d
.loop:
    cmp r14d, r13d
    jae .done
    mov eax, [r12 + r14 * 8]
    mov ecx, [r12 + r14 * 8 + 4]
    mov rdx, [state + rax * 8]
    mov [state + rcx * 8], rdx
    inc r14d
    jmp .loop
.done:
    ret

times 4096 - ($ - $$) db 0
data:
swap:
    dd 2, 1
    dd 1, 2
cycle:
    dd 2, 1
    dd 3, 2
    dd 1, 3
out:
    times 128 dq 0
work:
    times 64 dq 0
state:
    times 8 dq 0
end:
