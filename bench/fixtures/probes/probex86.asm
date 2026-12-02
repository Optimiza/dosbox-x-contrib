; Run 512 KB of `mov ax,[bx]` from memory DOS grants, after filling the x86 core's cache.
bits 16
org 100h

%define SEGS 8
%define PARS (SEGS*0x1000)

    mov bx, 0x1000              ; keep this program's own 64 KB
    mov ah, 4ah
    int 21h

    mov bx, PARS                ; the code to fill
    mov ah, 48h
    int 21h
    jc fail
    mov [base], ax

    mov bx, 0
    push cs
    pop ax
    mov [cs_seg], ax

    mov dx, [base]
.fill:
    mov es, dx
    xor di, di
%ifdef BYTEOP
    mov cx, 0x7ff0              ; 65520 bytes, the far jump starts at 0xfff0
    mov al, 0x40                ; inc ax, no saved entry
    rep stosb
%else
    mov cx, 0x7ff8              ; 65520 bytes, the far jump starts at 0xfff0
    mov ax, 0x078b              ; mov ax,[bx], a saved entry per opcode
    rep stosw
%endif

    mov cx, dx                  ; the jump's segment
    add cx, 0x1000
    mov ax, [base]
    add ax, PARS
    cmp cx, ax
    jne .next_seg
    mov cx, [cs_seg]
    mov word [cs_target], done
    jmp .write_jump
.next_seg:
    mov word [cs_target], 0
.write_jump:
    mov di, 0xfff0
    mov byte [es:di], 0xea      ; jmp far
    inc di
    mov ax, [cs_target]
    stosw
    mov ax, cx
    stosw

    add dx, 0x1000
    mov ax, [base]
    add ax, PARS
    cmp dx, ax
    jb .fill

    mov ax, [base]
    push ax
    xor ax, ax
    push ax
    retf

fail:
    mov dx, fail_msg
    mov ah, 09h
    int 21h
    mov ax, 4c01h
    int 21h

done:
    mov dx, ok_msg
    mov ah, 09h
    int 21h
    mov ax, 4c00h
    int 21h

base dw 0
cs_seg dw 0
cs_target dw 0
ok_msg db 'PROBEX86-OK', 13, 10, '$'
fail_msg db 'PROBEX86-NOMEM', 13, 10, '$'
