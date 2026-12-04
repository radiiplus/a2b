; Linear scan for one block and four registers, with no spills or generated calls.
scan:
    mov rbx, [tape]
    mov r12d, [rbx + 8]
    mov r14d, [rbx + 32]
    lea rdi, [firsts]
    mov eax, -1
    mov ecx, 256
    rep stosd
    lea rdi, [lasts]
    xor eax, eax
    mov ecx, 256
    rep stosd
    lea rdi, [assign]
    mov eax, 0xff
    mov ecx, 256
    rep stosb
    lea rdi, [owners]
    xor eax, eax
    mov ecx, 4
    rep stosd

    xor r13d, r13d
.ranges:
    cmp r13d, r12d
    jae .assign
    mov eax, r13d
    imul eax, 64
    add eax, r14d
    lea r15, [rbx + rax]
    movzx eax, word [r15]
    cmp eax, 1
    jb .uses
    cmp eax, 7
    jbe .def
    cmp eax, 13
    je .def
    cmp eax, 22
    jne .uses
.def:
    cmp byte [r15 + 8], 1
    jne .bad
    mov r9d, [r15 + 12]
    test r9d, r9d
    jz .bad
    cmp r9d, 255
    ja .bad
    cmp dword [firsts + r9 * 4], -1
    jne .bad
    mov [firsts + r9 * 4], r13d
    mov [lasts + r9 * 4], r13d
.uses:
    lea rsi, [r15 + 24]
    call mark
    test eax, eax
    jnz .bad
    lea rsi, [r15 + 40]
    call mark
    test eax, eax
    jnz .bad
    inc r13d
    jmp .ranges

.assign:
    xor r13d, r13d
.step:
    cmp r13d, r12d
    jae .ok
    mov eax, r13d
    imul eax, 64
    add eax, r14d
    lea r15, [rbx + rax]
    mov eax, r13d
    imul eax, 64
    add eax, r14d
    lea r15, [rbx + rax]
    movzx eax, word [r15]
    cmp eax, 1
    jb .special
    cmp eax, 7
    jbe .allocate
    cmp eax, 13
    je .allocate
    cmp eax, 22
    jne .special
.allocate:
    mov r9d, [r15 + 12]
    xor r10d, r10d
.expire:
    cmp r10d, 4
    jae .choose
    mov r11d, [owners + r10 * 4]
    test r11d, r11d
    jz .expnext
    mov eax, [lasts + r11 * 4]
    cmp eax, r13d
    jae .expnext
    mov dword [owners + r10 * 4], 0
.expnext:
    inc r10d
    jmp .expire
.choose:
    xor r10d, r10d
.free:
    cmp r10d, 4
    jae .bad
    cmp dword [owners + r10 * 4], 0
    je .got
    inc r10d
    jmp .free
.got:
    mov [owners + r10 * 4], r9d
    mov [assign + r9], r10b
    jmp .next
.special:
.next:
    inc r13d
    jmp .step
.ok:
    mov dword [reg], 0
    xor eax, eax
    ret
.bad:
    mov eax, 6
    ret

; Record a value use at the current operation index.
mark:
    cmp byte [rsi], 1
    je .value
    cmp byte [rsi], 3
    jne .ok
.value:
    mov r9d, [rsi + 4]
    test r9d, r9d
    jz .bad
    cmp r9d, 255
    ja .bad
    cmp dword [firsts + r9 * 4], -1
    je .bad
    mov [lasts + r9 * 4], r13d
.ok:
    xor eax, eax
    ret
.bad:
    mov eax, 1
    ret
