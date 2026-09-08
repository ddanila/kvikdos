; Shrink must conserve the arena end, and AH=48 must report all usable paragraphs.
bits 16
cpu 8086
org 100h
    mov sp, 0ff0h
    mov ax, [2]
    mov [arena_end], ax
    mov bx, 100h
    mov ah, 4ah
    int 21h
    jc fail
    mov ax, ds
    add ax, 100h
    mov es, ax                    ; New free MCB (not its data segment).
    cmp byte [es:0], 'Z'
    jne fail
    mov dx, [es:3]
    inc ax
    add ax, dx
    cmp ax, [arena_end]
    jne fail
    mov [available], dx
    xor si, si
strategy:
    mov bx, si
    mov ax, 5801h
    int 21h
    jc fail
    mov bx, 0ffffh
    mov ah, 48h
    int 21h
    jnc fail
    cmp ax, 8
    jne fail
    cmp bx, [available]
    jne fail
    mov ah, 48h                   ; The reported maximum must be allocatable.
    int 21h
    jc fail
    mov es, ax
    add ax, bx
    cmp ax, [arena_end]
    jne fail
    mov ah, 49h
    int 21h
    jc fail
    inc si
    cmp si, 3
    jb strategy
    mov dx, passed
    mov ah, 9
    int 21h
    mov ax, 4c00h
    int 21h
fail:
    mov ax, 4c01h
    int 21h
arena_end dw 0
available dw 0
passed db 'ARENA_BOUNDARY_PASS',13,10,'$'
