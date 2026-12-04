build:
    lea rdi, [image]
    xor eax, eax
    mov ecx, 1024
    rep stosb
    mov dword [image], 0x464c457f
    mov word [image + 4], 0x0102
    mov byte [image + 6], 1
    mov word [image + 16], 2
    cmp dword [arch], 0
    je .x86
    mov word [image + 18], 183
    jmp .machine
.x86:
    mov word [image + 18], 62
.machine:
    mov dword [image + 20], 1
    mov rax, [start]
    add rax, 0x400000
    mov [image + 24], rax
    mov qword [image + 32], 64
    mov qword [image + 40], 0
    mov dword [image + 48], 0
    mov word [image + 52], 64
    mov word [image + 54], 56
    mov word [image + 56], 1
    mov word [image + 58], 0
    mov word [image + 60], 0
    mov word [image + 62], 0
    mov dword [image + 64], 1
    mov dword [image + 68], 5
    mov qword [image + 72], 0
    mov qword [image + 80], 0x400000
    mov qword [image + 88], 0x400000
    mov rax, [size]
    mov [image + 96], rax
    mov [image + 104], rax
    mov qword [image + 112], 0x1000
    xor eax, eax
    ret
