; Select fixed-width x86-64 forms for the allocated one-block integer slice.
select:
    mov rbx, [tape]
    mov r12d, [rbx + 8]
    mov r14d, [rbx + 32]
    lea r13, [body]
    xor r15d, r15d
.each:
    cmp r15d, r12d
    jae .finish
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    movzx eax, word [rsi]
    cmp eax, 1
    je .constant
    cmp eax, 2
    je .move
    cmp eax, 13
    je .load
    cmp eax, 22
    je .load
    cmp eax, 14
    je .next
    cmp eax, 3
    jb .check
    cmp eax, 7
    jbe .arith
.check:
    cmp eax, 18
    je .ret
    jmp .bad
.constant:
    mov edi, [rsi + 12]
    call regid
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    mov edi, [rsi + 28]
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + rdi * 8]
    mov byte [r13], 0x48
    mov eax, [one]
    add al, 0xb8
    mov [r13 + 1], al
    mov edi, [rsi + 28]
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + rdi * 8]
    mov [r13 + 2], rax
    add r13, 10
    jmp .next
.load:
    mov edi, [rsi + 12]
    call regid
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    mov edi, [rsi + 12]
    mov rax, [values + rdi * 8]
    mov byte [r13], 0x48
    mov eax, [one]
    add al, 0xb8
    mov [r13 + 1], al
    mov edi, [rsi + 12]
    mov rax, [values + rdi * 8]
    mov [r13 + 2], rax
    add r13, 10
    jmp .next
.move:
    cmp byte [rsi + 24], 2
    je .immediate
    mov edi, [rsi + 12]
    call regid
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    mov edi, [rsi + 28]
    call regid
    cmp eax, 4
    jae .bad
    mov [two], eax
    mov byte [r13], 0x48
    mov byte [r13 + 1], 0x89
    mov eax, [two]
    shl eax, 3
    or eax, [one]
    add eax, 0xc0
    mov [r13 + 2], al
    add r13, 3
    jmp .next
.immediate:
    mov edi, [rsi + 12]
    call regid
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    mov edi, [rsi + 28]
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + rdi * 8]
    mov byte [r13], 0x48
    mov eax, [one]
    add al, 0xb8
    mov [r13 + 1], al
    mov edi, [rsi + 28]
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + rdi * 8]
    mov [r13 + 2], rax
    add r13, 10
    jmp .next
.arith:
    mov edi, [rsi + 12]
    call regid
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    mov edi, [rsi + 28]
    call regid
    cmp eax, 4
    jae .bad
    mov [two], eax
    mov eax, r15d
    imul eax, 64
    add eax, r14d
    lea rsi, [rbx + rax]
    mov edi, [rsi + 44]
    call regid
    cmp eax, 4
    jae .bad
    mov [three], eax
    movzx eax, word [rsi]
    cmp eax, 3
    je .add
    cmp eax, 4
    je .sub
    cmp eax, 5
    je .and
    cmp eax, 6
    je .or
    cmp eax, 7
    je .xor
    jmp .bad
.add:
    mov byte [opcode], 0x01
    jmp .alu
.sub:
    mov byte [opcode], 0x29
    jmp .alu
.and:
    mov byte [opcode], 0x21
    jmp .alu
.or:
    mov byte [opcode], 0x09
    jmp .alu
.xor:
    mov byte [opcode], 0x31
.alu:
    mov byte [r13], 0x48
    mov byte [r13 + 1], 0x89
    mov eax, [two]
    shl eax, 3
    or eax, [one]
    add eax, 0xc0
    mov [r13 + 2], al
    add r13, 3
    mov byte [r13], 0x48
    mov al, [opcode]
    mov [r13 + 1], al
    mov eax, [three]
    shl eax, 3
    or eax, [one]
    add eax, 0xc0
    mov [r13 + 2], al
    add r13, 3
    jmp .next
.ret:
    mov edi, [rsi + 28]
    call regid
    cmp eax, 4
    jae .bad
    test eax, eax
    jz .exit
    shl eax, 3
    add eax, 0xc0
    mov byte [r13], 0x48
    mov byte [r13 + 1], 0x89
    mov [r13 + 2], al
    add r13, 3
.exit:
    mov byte [r13], 0xc3
    inc r13
.next:
    inc r15d
    jmp .each
.finish:
    lea rax, [body]
    sub r13, rax
    mov [length], r13
    cmp r13, 0
    je .bad
    cmp r13, 512
    ja .bad
    xor eax, eax
    ret
.bad:
    mov eax, 6
    ret

; EDI is a value id; EAX returns its physical register.
regid:
    test edi, edi
    jz .bad
    cmp edi, 255
    ja .bad
    movzx eax, byte [assign + rdi]
    cmp eax, 4
    jae .bad
    ret
.bad:
    mov eax, 6
    ret
