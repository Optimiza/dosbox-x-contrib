; 3,000 STI, then exit: before the fix the run never ended its dynrec block.
bits 16
org 100h

%rep 3000
    sti
%endrep

    mov dx, ok_msg
    mov ah, 09h
    int 21h
    mov ax, 4c00h
    int 21h

ok_msg db 'PROBE2B-OK', 13, 10, '$'
