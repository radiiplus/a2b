BITS 64

%ifdef wide
%define access 2
%else
%define access 1
%endif

%macro rec 13
    dw %1
    dw 0
    dd 1
    db %2, %3, %4, 0
    dd %5
    dd 0
    dd 0
    db %6, %7, %8, 0
    dd %9
%if %1 = 13 || %1 = 14
    dd 2
    dd 1
%else
    dd 0
    dd 0
%endif
    db %10, %11, %12, 0
    dd %13
    dd 0
    dd 0
    dd 0
    dd 0
%endmacro

dd 0x45504154
dw 1
dw 1
dd 5
dd 1
dd 1
dd 3
dd 0
dd 0
dd 64
dd 384
dd 416
dd 448
dd 472
dd 472
%ifdef arm
dd 1
%else
dd 0
%endif
dd 0

; const v1, byte offset zero (or an invalid high unsigned offset).
rec 1, 1, 2, 8, 1, 2, 2, 8, 1, 0, 0, 0, 0
; const v2, value 42, truncated to the selected access width.
rec 1, 1, 1, access, 2, 2, 1, access, 2, 0, 0, 0, 0
; store [region2, v1], v2.
rec 14, 0, 0, 0, 0, 3, 1, access, 1, 1, 1, access, 2
; load v3, [region2, v1].
rec 13, 1, 1, access, 3, 3, 1, access, 1, 0, 0, 0, 0
; ret v3.
rec 18, 0, 0, 0, 0, 1, 1, access, 3, 0, 0, 0, 0

dd 1
dd 0
dd 5
dd 0
dd 0
dd 0
dd 0
dd 11

dd 2
dd 8
dq 0
dd 3
dd 0
dd 1
dd 0

dq 0
%ifdef under
dq 0xffffffffffffffff
%elifdef wide
dq 7
%else
dq 0
%endif
dq 42
