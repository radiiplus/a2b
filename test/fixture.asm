BITS 64

%ifdef lifetime
%define regioned 1
%endif
%ifdef unsafe
%define regioned 1
%endif

; Shared 240-byte const-zero/ret tape, or a small load tape for reference tests.
%ifdef magic
dd 0x45504158
%else
dd 0x45504154
%endif
%ifdef version
dw 2
%else
dw 1
%endif
%ifdef endian
dw 2
%else
dw 1
%endif
dd 2
dd 1
%ifdef regioned
dd 1
%else
dd 0
%endif
dd 2
dd 0
dd 0
%ifdef offset
dd 32
%else
dd 64
%endif
dd 192
%ifdef regioned
dd 224
dd 256
dd 272
dd 272
%else
dd 224
%ifdef overlap
dd 64
%else
dd 224
%endif
dd 240
dd 240
%endif
%ifdef arm
dd 1
%else
dd 0
%endif
dd 0

; const value1, signed i64 constant index1; selected mutations exercise validation.
%ifdef unsupported
dw 8
%elifdef region
dw 13
%elifdef lifetime
dw 13
%elifdef unsafe
dw 13
%else
dw 1
%endif
%ifdef unsafe
dw 1
%else
dw 0
%endif
%ifdef owner
dd 2
%else
dd 1
%endif
%ifdef width
db 1, 1, 3, 0
%else
db 1, 1, 8, 0
%endif
dd 1
dd 0
dd 0
%ifdef region
db 3, 1, 8, 0
dd 1
dd 3
dd 1
%elifdef lifetime
db 3, 1, 8, 0
dd 1
dd 2
dd 2
%elifdef unsafe
db 3, 1, 8, 0
dd 1
dd 2
dd 1
%else
db 2, 1, 8, 0
dd 1
dd 0
dd 0
%endif
%ifdef unsupported
db 2, 1, 8, 0
dd 1
dd 0
dd 0
dd 0
dd 0
%else
times 3 dq 0
%endif

; ret value1.
dw 18
dw 0
dd 1
times 2 dq 0
db 1, 1, 8, 0
%ifdef value
dd 2
%else
dd 1
%endif
dd 0
dd 0
times 3 dq 0

; One entry|exit|function block.
dd 1
dd 0
dd 2
%ifdef dangling
dd 2
%else
dd 0
%endif
dd 0
dd 0
%ifdef transfer
dd 1
%else
dd 0
%endif
dd 11

%ifdef regioned
; Region 2 is read/write data with lifetime token 1.
dd 2
dd 8
dq 0
dd 3
dd 0
dd 1
dd 0
%endif

; Null constant, then zero.
dq 0
%ifdef high
dq 0x1234000000000028
%elifdef short
db 0
%else
dq 0
%endif
%ifdef trailing
db 0
%endif
