; 2e: ask MSCDEX for a swapped channel routing, play the CD's first audio track, and let the
; emulator mix it. The image player reads a channel and writes the same frame back in the same
; pass, so a swapped routing loses one channel; the fix reads the frame before writing it.
bits 16
org 100h

%ifdef SWAP
    %define OUT0 1
    %define OUT1 0
%else
    %define OUT0 0
    %define OUT1 1
%endif

    ; the 1510 request wants the drive's own number, not its index among the CD drives
    mov ax, 1500h
    xor bx, bx
    int 2fh
    mov [unit], cx

    mov dx, devname
    mov ax, 3D00h
    int 21h
    jc fail_open
    mov [handle], ax

    ; IOCTL output, function 3: channel out and volume, one pair per channel
    mov dx, ctrl
    mov cx, 9
    mov bx, [handle]
    mov ax, 4403h
    int 21h
    jc fail_ioctl

    ; PLAY AUDIO (84h): HSG sector 0, 300 sectors (4 s)
    mov byte [req+2], 84h
    mov byte [req+0x0D], 0
    mov word [req+0x0E], 0
    mov word [req+0x10], 0
    mov word [req+0x12], 300
    mov word [req+0x14], 0
    mov bx, req
    mov cx, [unit]
    push ds
    pop es
    mov ax, 1510h
    int 2fh
    jc fail_play

    ; wait about 3.5 s on the BIOS tick
    mov ah, 0
    int 1Ah
    mov [tick0], dx
.wait:
    mov ah, 0
    int 1Ah
    sub dx, [tick0]
    cmp dx, 64
    jb .wait

    ; STOP AUDIO (85h)
    mov byte [req+2], 85h
    mov bx, req
    mov cx, [unit]
    push ds
    pop es
    mov ax, 1510h
    int 2fh

    mov bx, [handle]
    mov ah, 3Eh
    int 21h

    mov dx, okmsg
    mov ah, 9
    int 21h
    mov ax, 4c00h
    int 21h
fail_open:
    mov dx, f1
    jmp fail
fail_ioctl:
    mov dx, f2
    jmp fail
fail_play:
    mov dx, f3
    jmp fail
fail:
    mov ah, 9
    int 21h
    mov ax, 4c01h
    int 21h

devname db 'MSCD001',0
okmsg db 'PLAYCD-OK',13,10,'$'
f1 db "FAIL-OPEN",13,10,"$"
f2 db "FAIL-IOCTL",13,10,"$"
f3 db "FAIL-PLAY",13,10,"$"'
handle dw 0
tick0 dw 0
unit dw 0
align 4
req: times 26 db 0
ctrl:
    db 3
    db OUT0
    db 255
    db OUT1
    db 255
    db 0
    db 0
    db 0
    db 0
