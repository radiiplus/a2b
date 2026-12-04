; Select straight-line AArch64 integer forms for the Batch 9 slice.
arm:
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
    call .reg
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov edi, [rsi + 28]
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + rdi * 8]
    mov edi, [one]
    call .imm
    jmp .next
.move:
    mov edi, [rsi + 12]
    call .reg
    cmp eax, 4
    jae .bad
    mov [one], eax
    cmp byte [rsi + 24], 2
    je .immediate
    mov edi, [rsi + 28]
    call .reg
    cmp eax, 4
    jae .bad
    lea eax, [eax + 9]
    mov [two], eax
    jmp .copy
.immediate:
    mov edi, [rsi + 28]
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + rdi * 8]
    mov edi, [one]
    call .imm
    jmp .next
.copy:
    mov eax, 0xaa0003e0
    mov edx, [two]
    shl edx, 16
    or eax, edx
    add eax, [one]
    add eax, 9
    call .put
    jmp .next
.load:
    mov edi, [rsi + 12]
    call .reg
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov edi, [rsi + 12]
    mov rax, [values + rdi * 8]
    mov edi, [one]
    call .imm
    jmp .next
.arith:
    mov edi, [rsi + 12]
    call .reg
    cmp eax, 4
    jae .bad
    mov [one], eax
    mov edi, [rsi + 28]
    call .reg
    cmp eax, 4
    jae .bad
    mov [two], eax
    mov edi, [rsi + 44]
    call .reg
    cmp eax, 4
    jae .bad
    mov [three], eax
    ; Move the first source to the destination before applying the operation.
    mov eax, 0xaa0003e0
    mov edx, [two]
    add edx, 9
    shl edx, 16
    or eax, edx
    add eax, [one]
    add eax, 9
    call .put
    movzx eax, word [rsi]
    cmp eax, 3
    je .add
    cmp eax, 4
    je .sub
    cmp eax, 5
    je .and
    cmp eax, 6
    je .orr
    cmp eax, 7
    je .eor
    jmp .bad
.add:
    mov eax, 0x8b000000
    jmp .alu
.sub:
    mov eax, 0xcb000000
    jmp .alu
.and:
    mov eax, 0x8a000000
    jmp .alu
.orr:
    mov eax, 0xaa000000
    jmp .alu
.eor:
    mov eax, 0xca000000
.alu:
    mov edx, [three]
    add edx, 9
    shl edx, 16
    or eax, edx
    mov edx, [one]
    add edx, 9
    shl edx, 5
    or eax, edx
    add eax, [one]
    add eax, 9
    call .put
    jmp .next
.ret:
    mov edi, [rsi + 28]
    call .reg
    cmp eax, 4
    jae .bad
    mov edx, eax
    add edx, 9
    mov eax, 0xaa0003e0
    shl edx, 16
    or eax, edx
    call .put
    mov eax, 0xd65f03c0
    call .put
.next:
    inc r15d
    jmp .each
.finish:
    lea rax, [body]
    sub r13, rax
    mov [length], r13
    test r13, r13
    jz .bad
    cmp r13, 512
    ja .bad
    xor eax, eax
    ret
.bad:
    mov eax, 6
    ret

; EDI is a value id; EAX returns its allocation index.
.reg:
    test edi, edi
    jz .fail
    cmp edi, 255
    ja .fail
    movzx eax, byte [assign + rdi]
    cmp eax, 4
    jae .fail
    ret
.fail:
    mov eax, 6
    ret

.imm:
    mov r9, rax
    lea r8d, [rdi + 9]
    xor r10d, r10d
    xor r11d, r11d
.part:
    mov rdx, r9
    mov ecx, r10d
    shl ecx, 4
    shr rdx, cl
    and edx, 0xffff
    test edx, edx
    jz .skip
    test r11d, r11d
    jnz .keep
    mov eax, 0xd2800000
    mov r11d, 1
    jmp .word
.keep:
    mov eax, 0xf2800000
.word:
    mov ecx, r10d
    shl ecx, 21
    or eax, ecx
    mov ecx, edx
    shl ecx, 5
    or eax, ecx
    or eax, r8d
    call .put
.skip:
    inc r10d
    cmp r10d, 4
    jb .part
    test r11d, r11d
    jnz .done
    mov eax, 0xd2800000
    or eax, r8d
    call .put
.done:
    ret

.put:
    mov [r13], eax
    add r13, 4
    ret
