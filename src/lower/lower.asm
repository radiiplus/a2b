; Lower one straight-line block and evaluate its shadow values for validation.
lower:
    lea rdi, [values]
    xor eax, eax
    mov ecx, 256
    rep stosq
    lea rdi, [known]
    xor eax, eax
    mov ecx, 256
    rep stosb
    lea rdi, [memory]
    xor eax, eax
    mov ecx, 256
    rep stosb
    mov rbx, [tape]
    mov r12d, [rbx + 8]
    mov r14d, [rbx + 32]
    xor r13d, r13d
    mov byte [returned], 0
.each:
    cmp r13d, r12d
    jae .finish
    test byte [returned], 1
    jnz .bad
    mov eax, r13d
    imul eax, 64
    add eax, r14d
    lea r15, [rbx + rax]
    movzx eax, word [r15]
    cmp eax, 1
    je .constant
    cmp eax, 2
    je .move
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
    cmp eax, 22
    je .urem
    cmp eax, 13
    je .load
    cmp eax, 14
    je .storemem
    cmp eax, 18
    je .ret
    mov eax, 6
    ret
.constant:
    mov al, [r15 + 9]
    cmp al, [r15 + 25]
    jne .bad
    mov al, [r15 + 10]
    cmp al, [r15 + 26]
    jne .bad
    lea rsi, [r15 + 24]
    call read
    test edx, edx
    jnz .bad
    call mask
    mov edi, [r15 + 12]
    call save
    test edx, edx
    jnz .bad
    jmp .next
.move:
    mov al, [r15 + 9]
    cmp al, [r15 + 25]
    jne .bad
    mov al, [r15 + 10]
    cmp al, [r15 + 26]
    jne .bad
    lea rsi, [r15 + 24]
    call read
    test edx, edx
    jnz .bad
    call mask
    mov edi, [r15 + 12]
    call save
    test edx, edx
    jnz .bad
    jmp .next
.add:
    call operands
    cmp edx, 6
    je .unsupported
    test edx, edx
    jnz .bad
    add rax, rcx
    jmp .store
.sub:
    call operands
    cmp edx, 6
    je .unsupported
    test edx, edx
    jnz .bad
    sub rax, rcx
    jmp .store
.and:
    call operands
    cmp edx, 6
    je .unsupported
    test edx, edx
    jnz .bad
    and rax, rcx
    jmp .store
.or:
    call operands
    cmp edx, 6
    je .unsupported
    test edx, edx
    jnz .bad
    or rax, rcx
    jmp .store
.xor:
    call operands
    cmp edx, 6
    je .unsupported
    test edx, edx
    jnz .bad
    xor rax, rcx
    jmp .store
.urem:
    call operands
    cmp edx, 6
    je .unsupported
    test edx, edx
    jnz .bad
    cmp byte [r15 + 9], 2
    jne .bad
    test rcx, rcx
    jz .bad
    xor edx, edx
    div rcx
    mov rax, rdx
    jmp .store
.store:
    call mask
    mov edi, [r15 + 12]
    call save
    test edx, edx
    jnz .bad
    jmp .next
.load:
    mov al, [r15 + 9]
    cmp al, [r15 + 25]
    jne .bad
    mov al, [r15 + 10]
    cmp al, [r15 + 26]
    jne .bad
    lea rsi, [r15 + 24]
    call address
    test edx, edx
    jnz .bad
    xor eax, eax
    xor r9d, r9d
    xor r10d, r10d
.loadbyte:
    cmp r9d, [width]
    jae .loaded
    mov r11d, [offset]
    add r11d, r9d
    movzx edx, byte [memory + r11]
    mov cl, r10b
    shl rdx, cl
    or rax, rdx
    inc r9d
    add r10d, 8
    jmp .loadbyte
.loaded:
    cmp byte [r15 + 9], 1
    jne .signed
    cmp dword [width], 1
    je .signbyte
    cmp dword [width], 2
    je .signword
    cmp dword [width], 4
    je .signlong
    jmp .signed
.signbyte:
    movsx rax, al
    jmp .signed
.signword:
    movsx rax, ax
    jmp .signed
.signlong:
    movsxd rax, eax
.signed:
    mov edi, [r15 + 12]
    call save
    test edx, edx
    jnz .bad
    jmp .next
.storemem:
    mov al, [r15 + 41]
    cmp al, [r15 + 25]
    jne .bad
    mov al, [r15 + 42]
    cmp al, [r15 + 26]
    jne .bad
    lea rsi, [r15 + 24]
    call address
    test edx, edx
    jnz .bad
    lea rsi, [r15 + 40]
    call read
    test edx, edx
    jnz .bad
    mov [stored], rax
    xor r9d, r9d
.storebyte:
    cmp r9d, [width]
    jae .stored
    mov r11d, [offset]
    add r11d, r9d
    mov rax, [stored]
    mov [memory + r11], al
    shr qword [stored], 8
    inc r9d
    jmp .storebyte
.stored:
    jmp .next
.ret:
    lea rsi, [r15 + 24]
    call read
    test edx, edx
    jnz .bad
    mov [value], rax
    mov byte [returned], 1
.next:
    inc r13d
    jmp .each
.finish:
    cmp byte [returned], 1
    jne .bad
    xor eax, eax
    ret
.unsupported:
    mov eax, 6
    ret
.bad:
    mov eax, 7
    ret

; Read one value or constant operand. Return value in RAX and error in EDX.
read:
    movzx r8d, byte [rsi]
    cmp r8d, 1
    je .value
    cmp r8d, 2
    je .constant
    jmp .bad
.value:
    mov r9d, [rsi + 4]
    test r9d, r9d
    jz .bad
    cmp r9d, 255
    ja .bad
    cmp byte [known + r9], 1
    jne .bad
    mov rax, [values + r9 * 8]
    xor edx, edx
    ret
.constant:
    mov r9d, [rsi + 4]
    test r9d, r9d
    jz .bad
    cmp r9d, [rbx + 20]
    jae .bad
    mov edx, [rbx + 44]
    lea rdx, [rbx + rdx]
    mov rax, [rdx + r9 * 8]
    xor edx, edx
    ret
.bad:
    mov edx, 1
    xor eax, eax
    ret

; Read both integer sources. First result is RAX, second is RCX.
operands:
    cmp byte [r15 + 10], 8
    jne .unsupported
    movzx eax, word [r15]
    cmp eax, 3
    jb .read
    cmp eax, 7
    ja .read
    cmp byte [r15 + 24], 1
    jne .unsupported
    cmp byte [r15 + 40], 1
    jne .unsupported
.read:
    mov al, [r15 + 9]
    cmp al, [r15 + 25]
    jne .bad
    cmp al, [r15 + 41]
    jne .bad
    mov al, [r15 + 10]
    cmp al, [r15 + 26]
    jne .bad
    cmp al, [r15 + 42]
    jne .bad
    lea rsi, [r15 + 24]
    call read
    test edx, edx
    jnz .bad
    mov [first], rax
    lea rsi, [r15 + 40]
    call read
    test edx, edx
    jnz .bad
    mov rcx, rax
    mov rax, [first]
    xor edx, edx
    ret
.bad:
    mov edx, 1
    ret
.unsupported:
    mov edx, 6
    ret

; Store RAX in the destination id supplied in EDI. EDX reports malformed ids.
save:
    test edi, edi
    jz .bad
    cmp edi, 255
    ja .bad
    cmp byte [known + rdi], 0
    jne .bad
    mov [values + rdi * 8], rax
    mov byte [known + rdi], 1
    xor edx, edx
    ret
.bad:
    mov edx, 1
    ret

mask:
    movzx ecx, byte [r15 + 10]
    cmp ecx, 8
    je .done
    shl ecx, 3
    mov edx, 1
    shl rdx, cl
    dec rdx
    and rax, rdx
    cmp byte [r15 + 9], 1
    jne .done
    cmp byte [r15 + 10], 1
    je .signbyte
    cmp byte [r15 + 10], 2
    je .signword
    cmp byte [r15 + 10], 4
    jne .done
    movsxd rax, eax
    jmp .done
.signbyte:
    movsx rax, al
    jmp .done
.signword:
    movsx rax, ax
.done:
    ret

; Resolve a constant offset and prove the complete access fits static region 2.
address:
    cmp byte [rsi], 3
    jne .bad
    cmp dword [rsi + 8], 2
    jne .bad
    mov r9d, [rsi + 4]
    test r9d, r9d
    jz .bad
    cmp r9d, 255
    ja .bad
    cmp byte [known + r9], 1
    jne .bad
    mov rax, [values + r9 * 8]
    mov edx, 0xffffffff
    cmp rax, rdx
    ja .bad
    mov [offset], eax
    movzx eax, byte [rsi + 2]
    test eax, eax
    jz .bad
    cmp eax, 8
    ja .bad
    mov [width], eax
    mov edx, [rbx + 40]
    lea rdx, [rbx + rdx]
    mov ecx, [rdx + 4]
    cmp ecx, 256
    ja .bad
    cmp eax, ecx
    ja .bad
    sub ecx, eax
    cmp [offset], ecx
    ja .bad
    xor edx, edx
    ret
.bad:
    mov edx, 1
    ret
