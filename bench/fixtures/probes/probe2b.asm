; 2b: a run of STI must end its dynrec block.
; Each STI grants one extra opcode; before the fix every extra opcode was another STI, so the
; block never ended and its save_info_dynrec table (512 entries) overflowed at the block's close.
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
