%ifdef memory
%include "test/integration/memory.asm"
%elifdef narrow
%include "test/integration/memory.asm"
%elifdef negative
%include "test/integration/memory.asm"
%elifdef under
%include "test/integration/memory.asm"
%elifdef wide
%include "test/integration/memory.asm"
%elifdef zero
%include "test/fast/lower.asm"
%elifdef lower
%include "test/fast/lower.asm"
%elifdef direct
%include "test/fast/lower.asm"
%elifdef undef
%include "test/fast/lower.asm"
%elifdef duplicate
%include "test/fast/lower.asm"
%else
%include "test/fast/tape.asm"
%endif
