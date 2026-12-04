BITS 64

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
    dd 0
    dd 0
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
%ifdef zero
dd 4
dd 1
dd 0
dd 3
dd 0
dd 0
dd 64
dd 320
dd 352
dd 352
dd 376
dd 376
%else
dd 9
dd 1
dd 0
dd 3
dd 0
dd 0
dd 64
dd 640
dd 672
dd 672
dd 696
dd 696
%endif
%ifdef arm
dd 1
%else
dd 0
%endif
dd 0

%ifdef zero
rec 1, 1, 2, 8, 1, 2, 2, 8, 1, 0, 0, 0, 0
rec 1, 1, 2, 8, 2, 2, 2, 8, 2, 0, 0, 0, 0
rec 22, 1, 2, 8, 3, 1, 2, 8, 1, 1, 2, 8, 2
rec 18, 0, 0, 0, 0, 1, 2, 8, 3, 0, 0, 0, 0
%else
; Values 1 and 2 are constants; later records combine them deterministically.
%ifdef direct
rec 1, 1, 1, 8, 1, 2, 1, 8, 2, 0, 0, 0, 0
%else
rec 1, 1, 1, 8, 1, 2, 1, 8, 1, 0, 0, 0, 0
%endif
%ifdef duplicate
rec 1, 1, 1, 8, 1, 2, 1, 8, 2, 0, 0, 0, 0
%else
rec 1, 1, 1, 8, 2, 2, 1, 8, 2, 0, 0, 0, 0
%endif
rec 2, 1, 1, 8, 3, 1, 1, 8, 1, 0, 0, 0, 0
%ifdef direct
rec 3, 1, 1, 8, 4, 2, 1, 8, 1, 1, 1, 8, 2
%else
rec 3, 1, 1, 8, 4, 1, 1, 8, 3, 1, 1, 8, 2
%endif
rec 4, 1, 1, 8, 5, 1, 1, 8, 4, 1, 1, 8, 2
rec 5, 1, 1, 8, 6, 1, 1, 8, 5, 1, 1, 8, 1
rec 6, 1, 1, 8, 7, 1, 1, 8, 6, 1, 1, 8, 2
rec 7, 1, 1, 8, 8, 1, 1, 8, 7, 1, 1, 8, 2
%ifdef undef
rec 18, 0, 0, 0, 0, 1, 1, 8, 9, 0, 0, 0, 0
%else
rec 18, 0, 0, 0, 0, 1, 1, 8, 8, 0, 0, 0, 0
%endif
%endif

dd 1
dd 0
%ifdef zero
dd 4
%else
dd 9
%endif
dd 0
dd 0
dd 0
dd 0
dd 11

dq 0
%ifdef zero
dq 42
dq 0
%else
dq 42
dq 3
%endif
