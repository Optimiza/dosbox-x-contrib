; Fill the code cache with FWAITs, then run memory-form x87 in its fragmented tail.
bits 16
org 100h

    mov bx, 0
    mov si, 0
%rep FILL
    fwait
%endrep
%rep 2000
    fnstcw [bx+si]
%endrep

    mov dx, ok_msg
    mov ah, 09h
    int 21h
    mov ax, 4c00h
    int 21h

ok_msg db 'PROBE2C6-OK', 13, 10, '$'
