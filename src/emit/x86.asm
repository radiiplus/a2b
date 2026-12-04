emit:
    cld
    lea rsi, [stub]
    lea rdi, [image + 120]
    mov ecx, 14
    rep movsb
    lea rsi, [body]
    mov rdi, [entry]
    lea rdi, [image + rdi]
    mov rcx, [length]
    rep movsb
    mov rax, [length]
    add rax, 14
    mov [emitted], rax
    cmp rax, [pred]
    jne .bad
    xor eax, eax
    ret
.bad:
    mov eax, 5
    ret
