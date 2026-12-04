layout:
    mov qword [start], 120
    cmp dword [arch], 0
    jne .arm
    mov dword [stublen], 14
    mov rax, [start]
    add rax, [stublen]
    mov [entry], rax
    mov rdx, [length]
    add rdx, [stublen]
    mov [pred], rdx
    mov rdx, [start]
    add rdx, [pred]
    mov [size], rdx
    mov eax, 9
    mov [disp], eax
    ret
.arm:
    mov dword [stublen], 12
    mov rax, [start]
    add rax, [stublen]
    mov [entry], rax
    mov rdx, [length]
    add rdx, [stublen]
    mov [pred], rdx
    mov rdx, [start]
    add rdx, [pred]
    mov [size], rdx
    ret
