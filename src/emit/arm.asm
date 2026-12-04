copy:
    cld
    lea rsi, [stub]
    lea rdi, [image + 120]
    mov ecx, [stublen]
    rep movsb
    lea rsi, [body]
    mov rdi, [entry]
    lea rdi, [image + rdi]
    mov rcx, [length]
    rep movsb
    mov rax, [length]
    add rax, [stublen]
    mov [emitted], rax
    cmp rax, [pred]
    jne .bad
    xor eax, eax
    ret
.bad:
    mov eax, 5
    ret
