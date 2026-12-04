; Validate all Phase 1 tape structure before checking the implemented slice.
validate:
    mov rbx, [tape]
    cmp dword [rbx], 0x45504154
    jne .bad
    cmp word [rbx + 4], 1
    jne .bad
    cmp word [rbx + 6], 1
    jne .bad
    mov eax, [rbx + 56]
    test eax, 0xfffffffe
    jnz .bad
    mov [arch], eax
    cmp dword [rbx + 60], 0
    jne .bad
    call tables
    test eax, eax
    jnz .bad
    call blocks
    test eax, eax
    jnz .bad
    call regions
    test eax, eax
    jnz .bad
    call proofs
    test eax, eax
    jnz .bad
    call transfers
    test eax, eax
    jnz .bad
    call records
    cmp eax, 4
    je .bad
    test eax, eax
    jnz .unsupported
    jmp walk
.unsupported:
    mov eax, 6
    ret
.bad:
    mov eax, 4
    ret

tables:
    xor r12d, r12d
    mov r9, 64
.loop:
    movzx ecx, byte [fields + r12 * 2]
    mov r14d, [rbx + rcx]
    movzx ecx, byte [fields + r12 * 2 + 1]
    mov r13d, [rbx + rcx]
    cmp r13d, 64
    jb .bad
    cmp r13, r9
    jne .bad
    mov r8d, [widths + r12 * 4]
    mov eax, r13d
    and eax, 7
    test eax, eax
    jnz .bad
    mov rax, r14
    imul rax, r8
    mov rdx, r13
    add rdx, rax
    jc .bad
    cmp rdx, [len]
    ja .bad
    mov r9, rdx
    mov [starts + r12 * 8], r13
    mov [ends + r12 * 8], rdx
    mov [counts + r12 * 4], r14d
    inc r12
    cmp r12, 6
    jb .loop
    cmp r9, [len]
    jne .bad

    xor r12d, r12d
.outer:
    mov rax, [starts + r12 * 8]
    mov rdx, [ends + r12 * 8]
    cmp rax, rdx
    je .next
    lea r13, [r12 + 1]
.inner:
    cmp r13, 6
    jae .next
    cmp rax, [ends + r13 * 8]
    jae .again
    cmp [starts + r13 * 8], rdx
    jb .bad
.again:
    inc r13
    jmp .inner
.next:
    inc r12
    cmp r12, 6
    jb .outer
    xor eax, eax
    ret
.bad:
    mov eax, 4
    ret

blocks:
    mov eax, [rbx + 8]
    mov [recs], eax
    mov eax, [rbx + 12]
    mov [blks], eax
    mov eax, [rbx + 36]
    mov [block], eax
    mov dword [cursor], 0
    mov dword [edge], 0
    test eax, eax
    jz .bad
    xor r12d, r12d
.each:
    cmp r12d, [blks]
    jae .successors
    mov eax, r12d
    imul eax, 32
    add eax, [block]
    lea r13, [rbx + rax]
    mov eax, [r13]
    test eax, eax
    jz .bad
    mov [owner], eax
    mov eax, [r13 + 4]
    cmp eax, [cursor]
    jne .bad
    mov edx, [r13 + 8]
    test edx, edx
    jz .bad
    mov eax, [cursor]
    add eax, edx
    jc .bad
    cmp eax, [recs]
    ja .bad
    mov [cursor], eax
    mov eax, [r13 + 20]
    cmp eax, [edge]
    jne .bad
    mov edx, [r13 + 24]
    add eax, edx
    jc .bad
    cmp eax, [counts + 20]
    ja .bad
    mov [edge], eax
    mov eax, [r13 + 28]
    test eax, 0xfffffff0
    jnz .bad
    mov eax, [r13 + 12]
    call lookup
    test eax, eax
    jnz .bad
    mov eax, [r13 + 16]
    call lookup
    test eax, eax
    jnz .bad
    mov r14d, [r13 + 4]
    mov r15d, [r13 + 8]
    add r15d, r14d
    mov r10d, r14d
.owner:
    cmp r10d, r15d
    jae .owned
    mov eax, r14d
    imul eax, 64
    add eax, [rbx + 32]
    lea rsi, [rbx + rax]
    mov eax, [rsi + 4]
    cmp eax, [owner]
    jne .bad
    inc r10d
    jmp .owner
.owned:
    inc r12d
    jmp .each
.successors:
    cmp dword [cursor], 0
    je .bad
    mov eax, [cursor]
    cmp eax, [recs]
    jne .bad
    mov eax, [edge]
    cmp eax, [counts + 20]
    jne .bad
    ; Block ids are unique.
    xor r12d, r12d
.unique:
    cmp r12d, [blks]
    jae .ok
    mov eax, r12d
    imul eax, 32
    add eax, [block]
    lea r13, [rbx + rax]
    lea r14d, [r12d + 1]
.compare:
    cmp r14d, [blks]
    jae .unext
    mov eax, r14d
    imul eax, 32
    add eax, [block]
    mov edx, [r13]
    cmp edx, [rbx + rax]
    je .bad
    inc r14d
    jmp .compare
.unext:
    inc r12d
    jmp .unique
.ok:
    xor eax, eax
    ret
.bad:
    mov eax, 4
    ret

; EAX is a block id or zero. Return zero only for an existing nonzero id.
lookup:
    test eax, eax
    jz .empty
    mov r10d, eax
    xor r11d, r11d
.find:
    cmp r11d, [blks]
    jae .missing
    mov ecx, r11d
    imul ecx, 32
    add ecx, [block]
    cmp r10d, [rbx + rcx]
    je .found
    inc r11d
    jmp .find
.found:
    xor eax, eax
    ret
.empty:
    xor eax, eax
    ret
.missing:
    mov eax, 1
    ret

regions:
    mov eax, [rbx + 16]
    mov [regs], eax
    mov eax, [rbx + 40]
    mov [region], eax
    xor r12d, r12d
.each:
    cmp r12d, [regs]
    jae .unique
    mov eax, r12d
    imul eax, 32
    add eax, [region]
    lea r13, [rbx + rax]
    mov eax, [r13]
    cmp eax, 1
    jb .bad
    cmp eax, 4
    ja .bad
    mov [rid], eax
    mov eax, [r13 + 4]
    test eax, eax
    jz .bad
    cmp eax, 0x01000000
    ja .bad
    mov eax, [r13 + 16]
    test eax, 0xfffffff8
    jnz .bad
    mov eax, [r13 + 20]
    cmp eax, 1
    ja .bad
    cmp dword [r13 + 24], 0
    je .bad
    cmp dword [r13 + 28], 0
    jne .bad
    mov eax, [rid]
    cmp eax, 1
    jne .notcode
    cmp dword [r13 + 16], 5
    jne .bad
    cmp dword [r13 + 20], 0
    jne .bad
    jmp .next
.notcode:
    cmp dword [r13 + 16], 3
    jne .bad
    mov eax, [rid]
    cmp eax, 4
    jne .notframe
    cmp dword [r13 + 4], 65536
    ja .bad
    cmp dword [r13 + 20], 1
    jne .bad
    jmp .next
.notframe:
    cmp dword [r13 + 20], 0
    jne .bad
.next:
    inc r12d
    jmp .each
.unique:
    xor r12d, r12d
.outer:
    cmp r12d, [regs]
    jae .ok
    mov eax, r12d
    imul eax, 32
    add eax, [region]
    lea r13, [rbx + rax]
    lea r14d, [r12d + 1]
.inner:
    cmp r14d, [regs]
    jae .nextunique
    mov eax, r14d
    imul eax, 32
    add eax, [region]
    mov edx, [r13]
    cmp edx, [rbx + rax]
    je .bad
    inc r14d
    jmp .inner
.nextunique:
    inc r12d
    jmp .outer
.ok:
    xor eax, eax
    ret
.bad:
    mov eax, 4
    ret

proofs:
    mov eax, [rbx + 24]
    mov [profs], eax
    mov eax, [rbx + 48]
    mov [proof], eax
    xor r12d, r12d
.each:
    cmp r12d, [profs]
    jae .unique
    mov eax, r12d
    imul eax, 32
    add eax, [proof]
    lea r13, [rbx + rax]
    mov eax, [r13]
    test eax, eax
    jz .bad
    mov [cert], eax
    mov eax, [r13 + 4]
    test eax, eax
    jz .bad
    mov [target], eax
    mov r9d, [regs]
    xor r10d, r10d
.region:
    cmp r10d, r9d
    jae .bad
    mov eax, r10d
    imul eax, 32
    add eax, [region]
    mov edx, [target]
    cmp [rbx + rax], edx
    je .found
    inc r10d
    jmp .region
.found:
    mov r14d, [rbx + rax + 4]
    mov rax, [r13 + 8]
    cmp rax, [r13 + 16]
    ja .bad
    mov edx, [r13 + 24]
    cmp edx, 1
    je .width
    cmp edx, 2
    je .width
    cmp edx, 4
    je .width
    cmp edx, 8
    jne .bad
.width:
    cmp r14d, edx
    jb .bad
    sub r14d, edx
    cmp [r13 + 16], r14
    ja .bad
    mov eax, [r13 + 28]
    cmp eax, 15
    jne .bad
    inc r12d
    jmp .each
.unique:
    xor r12d, r12d
.outer:
    cmp r12d, [profs]
    jae .ok
    mov eax, r12d
    imul eax, 32
    add eax, [proof]
    lea r13, [rbx + rax]
    lea r14d, [r12d + 1]
.inner:
    cmp r14d, [profs]
    jae .nextunique
    mov eax, r14d
    imul eax, 32
    add eax, [proof]
    mov edx, [r13]
    cmp edx, [rbx + rax]
    je .bad
    inc r14d
    jmp .inner
.nextunique:
    inc r12d
    jmp .outer
.ok:
    xor eax, eax
    ret
.bad:
    mov eax, 4
    ret

transfers:
    mov eax, [rbx + 28]
    mov [edges], eax
    mov eax, [rbx + 52]
    mov [etab], eax
    xor r12d, r12d
.each:
    cmp r12d, [edges]
    jae .ok
    mov eax, r12d
    imul eax, 24
    add eax, [etab]
    lea r13, [rbx + rax]
    mov eax, [r13]
    test eax, eax
    jz .bad
    mov [src], eax
    call lookup
    test eax, eax
    jnz .bad
    mov eax, [r13 + 4]
    test eax, eax
    jz .bad
    mov [dst], eax
    call lookup
    test eax, eax
    jnz .bad
    mov eax, [r13 + 8]
    test eax, eax
    jz .bad
    mov eax, [r13 + 12]
    test eax, eax
    jz .bad
    cmp dword [r13 + 16], 0
    jne .bad
    cmp dword [r13 + 20], 0
    jne .bad
    ; Destination must be one of the source block's declared successors.
    xor r10d, r10d
.source:
    cmp r10d, [blks]
    jae .bad
    mov eax, r10d
    imul eax, 32
    add eax, [block]
    mov edx, [src]
    cmp [rbx + rax], edx
    je .edge
    inc r10d
    jmp .source
.edge:
    ; Each transfer record must fall inside its source block's declared range.
    mov ecx, [rbx + rax + 20]
    cmp r12d, ecx
    jb .bad
    mov edx, [rbx + rax + 24]
    add ecx, edx
    jc .bad
    cmp r12d, ecx
    jae .bad
    mov edx, [dst]
    cmp [rbx + rax + 12], edx
    je .dupstart
    cmp [rbx + rax + 16], edx
    jne .bad
.dupstart:
    xor r11d, r11d
.dups:
    cmp r11d, r12d
    jae .next
    mov eax, r11d
    imul eax, 24
    add eax, [etab]
    cmp [rbx + rax + 4], edx
    jne .dupnext
    mov ecx, [r13 + 8]
    cmp [rbx + rax + 8], ecx
    je .bad
.dupnext:
    inc r11d
    jmp .dups
.next:
    inc r12d
    jmp .each
.ok:
    xor eax, eax
    ret
.bad:
    mov eax, 4
    ret

records:
    mov eax, [rbx + 8]
    mov [recs], eax
    mov eax, [rbx + 32]
    mov [base], eax
    xor r12d, r12d
    mov dword [unsupported], 0
.each:
    cmp r12d, [recs]
    jae .finish
    mov eax, r12d
    imul eax, 64
    add eax, [base]
    lea r13, [rbx + rax]
    movzx eax, word [r13]
    cmp eax, 22
    ja .bad
    movzx eax, word [r13 + 2]
    test eax, 0xfffe
    jnz .bad
    mov [flags], eax
    test eax, eax
    jz .opok
    movzx ecx, word [r13]
    cmp ecx, 13
    je .opok
    cmp ecx, 14
    jne .bad
.opok:
    cmp dword [r13 + 56], 0
    jne .bad
    mov eax, [r13 + 60]
    test eax, eax
    jz .operands
    cmp eax, [counts + 16]
    ja .bad
.operands:
    lea rsi, [r13 + 8]
    call operand
    test eax, eax
    jnz .bad
    lea rsi, [r13 + 24]
    call operand
    test eax, eax
    jnz .bad
    lea rsi, [r13 + 40]
    call operand
    test eax, eax
    jnz .bad
    movzx eax, word [r13]
    cmp eax, 1
    je .constshape
    cmp eax, 18
    je .retshape
    cmp eax, 13
    je .loadshape
    cmp eax, 14
    je .storeshape
    cmp eax, 3
    jb .shapeok
    cmp eax, 7
    jbe .arithshape
    jmp .shapeok
.arithshape:
    cmp byte [r13 + 8], 1
    jne .bad
    cmp byte [r13 + 24], 1
    jne .unsupported
    cmp byte [r13 + 40], 1
    jne .unsupported
    mov al, [r13 + 9]
    cmp al, [r13 + 25]
    jne .unsupported
    cmp al, [r13 + 41]
    jne .unsupported
    cmp byte [r13 + 10], 8
    jne .unsupported
    cmp byte [r13 + 26], 8
    jne .unsupported
    cmp byte [r13 + 42], 8
    jne .unsupported
    jmp .shapeok
.constshape:
    cmp byte [r13 + 8], 1
    jne .bad
    cmp byte [r13 + 24], 2
    jne .bad
    cmp qword [r13 + 40], 0
    jne .bad
    jmp .shapeok
.retshape:
    cmp qword [r13 + 8], 0
    jne .bad
    cmp byte [r13 + 24], 1
    jne .bad
    cmp qword [r13 + 40], 0
    jne .bad
    jmp .shapeok
.loadshape:
    cmp byte [r13 + 8], 1
    jne .bad
    cmp byte [r13 + 24], 3
    jne .bad
    cmp qword [r13 + 40], 0
    jne .bad
    jmp .shapeok
.storeshape:
    cmp qword [r13 + 8], 0
    jne .bad
    cmp byte [r13 + 24], 3
    jne .bad
    cmp byte [r13 + 40], 1
    jne .bad
.shapeok:
    mov eax, [r13 + 60]
    test eax, eax
    jz .certok
    movzx ecx, word [r13]
    cmp ecx, 13
    je .certmem
    cmp ecx, 14
    jne .bad
.certmem:
    dec eax
    imul eax, 32
    add eax, [proof]
    lea r14, [rbx + rax]
    mov edx, [r13 + 32]
    cmp [r14 + 4], edx
    jne .bad
    movzx edx, byte [r13 + 26]
    cmp [r14 + 24], edx
    jne .bad
.certok:
    inc r12d
    jmp .each
.finish:
    xor eax, eax
    ret
.bad:
    mov eax, 4
    ret
.unsupported:
    mov eax, 6
    ret

; Validate one inline operand. ESI addresses its first byte.
operand:
    movzx eax, byte [rsi]
    cmp eax, 6
    ja .bad
    test eax, eax
    jnz .notnull
    cmp qword [rsi], 0
    jne .bad
    cmp qword [rsi + 8], 0
    jne .bad
    xor eax, eax
    ret
.notnull:
    movzx ecx, byte [rsi + 1]
    cmp ecx, 4
    ja .bad
    movzx edx, byte [rsi + 2]
    cmp edx, 0
    je .widthzero
    cmp edx, 1
    je .widthok
    cmp edx, 2
    je .widthok
    cmp edx, 4
    je .widthok
    cmp edx, 8
    jne .bad
.widthok:
    movzx r8d, byte [rsi + 3]
    test r8d, 0xc0
    jnz .bad
    test r8d, 0x38
    jnz .bad
    cmp eax, 1
    je .value
    cmp eax, 2
    je .constant
    cmp eax, 3
    je .memory
    cmp eax, 4
    je .reference
    cmp eax, 5
    je .block
    cmp eax, 6
    je .status
    jmp .bad
.widthzero:
    cmp eax, 4
    je .widthok
    cmp eax, 5
    je .widthok
    cmp eax, 6
    je .widthok
    jmp .bad
.value:
    test r8d, 4
    jnz .bad
    cmp ecx, 1
    je .valuetype
    cmp ecx, 2
    jne .bad
.valuetype:
    cmp edx, 0
    je .bad
    cmp dword [rsi + 4], 0
    je .bad
    cmp dword [rsi + 8], 0
    jne .bad
    cmp dword [rsi + 12], 0
    jne .bad
    xor eax, eax
    ret
.constant:
    test r8d, 0x0e
    jnz .bad
    cmp ecx, 1
    je .consttype
    cmp ecx, 2
    jne .bad
.consttype:
    cmp edx, 0
    je .bad
    mov eax, [rsi + 4]
    test eax, eax
    jz .bad
    cmp eax, [counts + 12]
    jae .bad
    cmp dword [rsi + 8], 0
    jne .bad
    cmp dword [rsi + 12], 0
    jne .bad
    xor eax, eax
    ret
.memory:
    cmp ecx, 1
    je .memtype
    cmp ecx, 2
    jne .bad
.memtype:
    cmp edx, 0
    je .bad
    cmp dword [rsi + 4], 0
    je .bad
    mov eax, [rsi + 8]
    test eax, eax
    jz .bad
    mov [target], eax
    mov eax, [rsi + 12]
    test eax, eax
    jz .bad
    mov [life], eax
    mov r9d, [regs]
    xor r10d, r10d
    mov r11d, [region]
.regionfind:
    cmp r10d, r9d
    jae .bad
    mov eax, r10d
    imul eax, 32
    add eax, r11d
    mov edx, [target]
    cmp [rbx + rax], edx
    je .regionhit
    inc r10d
    jmp .regionfind
.regionhit:
    mov edx, [life]
    cmp [rbx + rax + 24], edx
    jne .bad
    mov eax, [flags]
    test eax, eax
    jz .memok
    test byte [rsi + 3], 4
    jz .bad
.memok:
    mov eax, [flags]
    and eax, 1
    movzx edx, byte [rsi + 3]
    and edx, 4
    shr edx, 2
    cmp eax, edx
    jne .bad
    xor eax, eax
    ret
.reference:
    test r8d, r8d
    jnz .bad
    cmp ecx, 3
    jne .bad
    cmp edx, 0
    jne .bad
    cmp dword [rsi + 4], 0
    je .bad
    mov eax, [rsi + 8]
    test eax, eax
    jz .bad
    mov [target], eax
    mov eax, [rsi + 12]
    test eax, eax
    jz .bad
    mov [life], eax
    jmp .findregion
.findregion:
    mov r9d, [regs]
    xor r10d, r10d
.search:
    cmp r10d, r9d
    jae .bad
    mov eax, r10d
    imul eax, 32
    add eax, [region]
    mov edx, [target]
    cmp [rbx + rax], edx
    je .refhit
    inc r10d
    jmp .search
.refhit:
    mov ecx, [life]
    cmp [rbx + rax + 24], ecx
    jne .bad
    xor eax, eax
    ret
.block:
    test r8d, r8d
    jnz .bad
    cmp ecx, 0
    jne .bad
    cmp edx, 0
    jne .bad
    mov eax, [rsi + 4]
    test eax, eax
    jz .bad
    call lookup
    ret
.status:
    test r8d, r8d
    jnz .bad
    cmp ecx, 4
    jne .bad
    cmp edx, 0
    jne .bad
    cmp dword [rsi + 4], 0
    je .bad
    cmp qword [rsi + 8], 0
    jne .bad
    xor eax, eax
    ret
.bad:
    mov eax, 1
    ret

walk:
    cmp dword [rbx + 12], 1
    jne .unsupported
    cmp dword [rbx + 16], 1
    ja .unsupported
    cmp dword [rbx + 24], 0
    jne .unsupported
    cmp dword [rbx + 28], 0
    jne .unsupported
    cmp dword [rbx + 20], 2
    jb .unsupported
    mov eax, [rbx + 8]
    cmp eax, 2
    jb .unsupported
    cmp eax, 32
    ja .unsupported
    mov edx, eax
    imul edx, 64
    add edx, 64
    cmp edx, [rbx + 36]
    jne .unsupported
    add edx, 32
    cmp edx, [rbx + 40]
    jne .unsupported
    mov ecx, [rbx + 16]
    imul ecx, 32
    add edx, ecx
    cmp edx, [rbx + 44]
    jne .unsupported
    mov ecx, [rbx + 20]
    shl ecx, 3
    add edx, ecx
    cmp edx, [rbx + 48]
    jne .unsupported
    cmp edx, [rbx + 52]
    jne .unsupported
    cmp rdx, [len]
    jne .unsupported
    mov eax, [rbx + 36]
    lea rsi, [rbx + rax]
    cmp dword [rsi], 1
    jne .unsupported
    cmp dword [rsi + 4], 0
    jne .unsupported
    mov eax, [rbx + 8]
    cmp [rsi + 8], eax
    jne .unsupported
    cmp dword [rsi + 12], 0
    jne .unsupported
    cmp dword [rsi + 16], 0
    jne .unsupported
    cmp dword [rsi + 20], 0
    jne .unsupported
    cmp dword [rsi + 24], 0
    jne .unsupported
    cmp dword [rsi + 28], 11
    jne .unsupported
    cmp dword [rbx + 16], 0
    je .noregion
    mov eax, [rbx + 40]
    lea rsi, [rbx + rax]
    cmp dword [rsi], 2
    jne .unsupported
    cmp dword [rsi + 4], 256
    ja .unsupported
    cmp qword [rsi + 8], 0
    jne .unsupported
.noregion:
    mov eax, [rbx + 44]
    cmp qword [rbx + rax], 0
    jne .unsupported
    xor eax, eax
    ret
.unsupported:
    mov eax, 6
    ret

fields:
    db 8, 32, 12, 36, 16, 40, 20, 44, 24, 48, 28, 52
widths:
    dd 64, 32, 32, 8, 32, 24
