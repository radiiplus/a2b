; Resolve parallel value copies into a safe sequential schedule.
; RDI=input pairs, ESI=count, RDX=output pairs, RCX=scratch pairs, R8D=free temp id.
; Each pair is source,destination as two unsigned 32-bit ids. Output capacity is 2*count.
; Return the output pair count, or -1 for an invalid request.
resolve:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12, rdi
    mov r13d, esi
    mov r14, rdx
    mov r15, rcx
    mov ebx, r8d
    xor r10d, r10d
    cmp r13d, 64
    ja .bad
    test r13d, r13d
    jz .done
    test r12, r12
    jz .bad
    test r14, r14
    jz .bad
    test r15, r15
    jz .bad
    test ebx, ebx
    jz .bad
    xor r10d, r10d
.check:
    cmp r10d, r13d
    jae .copy
    mov eax, [r12 + r10 * 8]
    mov edx, [r12 + r10 * 8 + 4]
    test eax, eax
    jz .bad
    test edx, edx
    jz .bad
    cmp eax, 255
    ja .bad
    cmp edx, 255
    ja .bad
    cmp eax, ebx
    je .bad
    cmp edx, ebx
    je .bad
    lea r11d, [r10d + 1]
.unique:
    cmp r11d, r13d
    jae .checked
    cmp [r12 + r11 * 8 + 4], edx
    je .bad
    cmp [r12 + r11 * 8], ebx
    je .bad
    cmp [r12 + r11 * 8 + 4], ebx
    je .bad
    inc r11d
    jmp .unique
.checked:
    inc r10d
    jmp .check
.copy:
    mov rsi, r12
    mov rdi, r15
    mov ecx, r13d
    cld
    rep movsq
    mov r9d, r13d
    xor r10d, r10d
.step:
    test r9d, r9d
    jz .done
    xor r11d, r11d
.find:
    cmp r11d, r9d
    jae .cycle
    mov eax, [r15 + r11 * 8]
    mov edx, [r15 + r11 * 8 + 4]
    cmp eax, edx
    je .remove
    xor ecx, ecx
.used:
    cmp ecx, r9d
    jae .ready
    cmp edx, [r15 + rcx * 8]
    je .next
    inc ecx
    jmp .used
.ready:
    mov [r14 + r10 * 8], eax
    mov [r14 + r10 * 8 + 4], edx
    inc r10d
.remove:
    mov eax, r11d
.shift:
    lea ecx, [eax + 1]
    cmp ecx, r9d
    jae .removed
    mov rdx, [r15 + rcx * 8]
    mov [r15 + rax * 8], rdx
    inc eax
    jmp .shift
.removed:
    dec r9d
    jmp .step
.next:
    inc r11d
    jmp .find
.cycle:
    mov edx, [r15 + 4]
    mov [r14 + r10 * 8], edx
    mov [r14 + r10 * 8 + 4], ebx
    inc r10d
    xor r11d, r11d
.break:
    cmp r11d, r9d
    jae .step
    cmp edx, [r15 + r11 * 8]
    jne .again
    mov [r15 + r11 * 8], ebx
.again:
    inc r11d
    jmp .break
.done:
    mov eax, r10d
    jmp .return
.bad:
    mov rax, -1
.return:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
