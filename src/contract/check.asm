check:
    mov rax, [pred]
    cmp rax, [emitted]
    jne .bad
    mov rax, [start]
    add rax, [pred]
    cmp rax, [size]
    jne .bad
    cmp rax, 1024
    ja .bad
    cmp rax, [image + 96]
    jne .bad
    cmp rax, [image + 104]
    jne .bad
    mov rax, [start]
    add rax, [stublen]
    cmp rax, [entry]
    jne .bad
    cmp dword [arch], 0
    jne .arm
.x86:
    cmp dword [stublen], 14
    jne .bad
    cmp byte [image + 120], 0xe8
    jne .bad
    movsxd rax, dword [image + 121]
    add rax, 125
    cmp rax, [entry]
    jne .bad
    cmp byte [image + 134], 0x48
    jne .bad
    mov rax, [entry]
    add rax, [length]
    dec rax
    cmp byte [image + rax], 0xc3
    jne .bad
    jmp .elf
.arm:
    cmp dword [stublen], 12
    jne .bad
    cmp dword [image + 120], 0x94000003
    jne .bad
    cmp dword [image + 124], 0xd2800ba8
    jne .bad
    cmp dword [image + 128], 0xd4000001
    jne .bad
    mov rax, [start]
    add rax, 12
    cmp rax, [entry]
    jne .bad
    cmp qword [length], 8
    jb .bad
    mov rax, [entry]
    add rax, [length]
    sub rax, 4
    cmp dword [image + rax], 0xd65f03c0
    jne .bad
.elf:
    cmp dword [image], 0x464c457f
    jne .bad
    cmp word [image + 4], 0x0102
    jne .bad
    cmp byte [image + 6], 1
    jne .bad
    cmp qword [image + 8], 0
    jne .bad
    cmp word [image + 16], 2
    jne .bad
    cmp dword [image + 20], 1
    jne .bad
    cmp dword [arch], 0
    jne .other
    cmp word [image + 18], 62
    jne .bad
    jmp .valid
.other:
    cmp word [image + 18], 183
    jne .bad
.valid:
    mov rax, [start]
    add rax, 0x400000
    cmp [image + 24], rax
    jne .bad
    cmp qword [image + 32], 64
    jne .bad
    cmp qword [image + 40], 0
    jne .bad
    cmp dword [image + 48], 0
    jne .bad
    cmp word [image + 52], 64
    jne .bad
    cmp word [image + 54], 56
    jne .bad
    cmp word [image + 56], 1
    jne .bad
    cmp word [image + 58], 0
    jne .bad
    cmp word [image + 60], 0
    jne .bad
    cmp word [image + 62], 0
    jne .bad
    cmp dword [image + 64], 1
    jne .bad
    cmp dword [image + 68], 5
    jne .bad
    cmp qword [image + 72], 0
    jne .bad
    cmp qword [image + 80], 0x400000
    jne .bad
    cmp qword [image + 88], 0x400000
    jne .bad
    mov rax, [size]
    cmp [image + 96], rax
    jne .bad
    cmp [image + 104], rax
    jne .bad
    cmp qword [image + 112], 0x1000
    jne .bad
    xor eax, eax
    ret
.bad:
    mov eax, 5
    ret
