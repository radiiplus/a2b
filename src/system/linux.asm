system:
    cmp dword [arch], 0
    jne .arm
    mov byte [stub], 0xe8
    mov eax, [disp]
    mov [stub + 1], eax
    mov byte [stub + 5], 0x89
    mov byte [stub + 6], 0xc7
    mov dword [stub + 7], 0x00003cb8
    mov byte [stub + 11], 0
    mov word [stub + 12], 0x050f
    ret
.arm:
    mov dword [stub], 0x94000003
    mov dword [stub + 4], 0xd2800ba8
    mov dword [stub + 8], 0xd4000001
    ret
