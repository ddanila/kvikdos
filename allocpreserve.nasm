; Regression test: AH=48 must not clear a reused free block.
; Some real DOS programs retain bookkeeping in memory across free/allocate
; sequences.  Clearing here also corrupts COMMAND.COM while it loads a child.

bits 16
cpu 8086
org 100h

start:
        mov ah, 4ah
        mov bx, 20h
        int 21h
        jc error

        mov ah, 48h
        mov bx, 1
        int 21h
        jc error
        mov es, ax
        mov word [es:0], 0a55ah
        mov dx, ax

        mov ah, 49h
        int 21h
        jc error

        mov ah, 48h
        mov bx, 1
        int 21h
        jc error
        cmp ax, dx
        jne error
        mov es, ax
        cmp word [es:0], 0a55ah
        jne error

        mov ah, 9
        mov dx, ok_message
        int 21h
        mov ax, 4c00h
        int 21h

error:
        mov ah, 9
        mov dx, error_message
        int 21h
        mov ax, 4c01h
        int 21h

ok_message db 'alloc preserve OK', 13, 10, '$'
error_message db 'alloc preserve FAIL', 13, 10, '$'
