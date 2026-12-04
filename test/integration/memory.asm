BITS 64

%ifdef narrow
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
dd 9
dd 1
dd 1
dd 6
dd 0
dd 0
dd 64
dd 640
dd 672
dd 704
dd 752
dd 752
%ifdef arm
dd 1
%else
dd 0
%endif
dd 0

; This case uses a width-four constant as a folded region offset.
rec 1, 1, 2, 8, 1, 2, 2, 8, 1, 0, 0, 0, 0
rec 1, 1, 2, 1, 2, 2, 2, 1, 2, 0, 0, 0, 0
rec 14, 0, 0, 0, 0, 3, 2, 1, 1, 1, 2, 1, 2
rec 1, 1, 2, 8, 3, 2, 2, 8, 3, 0, 0, 0, 0
rec 1, 1, 2, 1, 4, 2, 2, 1, 4, 0, 0, 0, 0
rec 14, 0, 0, 0, 0, 3, 2, 1, 3, 1, 2, 1, 4
rec 1, 1, 2, 4, 5, 2, 2, 4, 5, 0, 0, 0, 0
rec 13, 1, 2, 1, 6, 3, 2, 1, 5, 0, 0, 0, 0
rec 18, 0, 0, 0, 0, 1, 2, 1, 6, 0, 0, 0, 0

dd 1
dd 0
dd 9
dd 0
dd 0
dd 0
dd 0
dd 11

dd 2
dd 16
dq 0
dd 3
dd 0
dd 1
dd 0

dq 0
dq 0
dq 1
dq 4
dq 2
dq 0x100000004
%elifdef negative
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
dd 3
dd 1
dd 1
dd 2
dd 0
dd 0
dd 64
dd 256
dd 288
dd 320
dd 336
dd 336
%ifdef arm
dd 1
%else
dd 0
%endif
dd 0

; A signed byte constant of 0xff must normalize to -1, not offset 255.
rec 1, 1, 1, 1, 1, 2, 1, 1, 1, 0, 0, 0, 0
rec 13, 1, 1, 1, 2, 3, 1, 1, 1, 0, 0, 0, 0
rec 18, 0, 0, 0, 0, 1, 1, 1, 2, 0, 0, 0, 0

dd 1
dd 0
dd 3
dd 0
dd 0
dd 0
dd 0
dd 11

dd 2
dd 256
dq 0
dd 3
dd 0
dd 1
dd 0

dq 0
dq 255
%else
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
%endif
