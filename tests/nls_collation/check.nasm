bits 16
cpu 8086
org 100h
    mov ax,6506h
    mov bx,-1
    mov dx,-1
    mov cx,5
    mov di,buffer
    int 21h
    jc fail
    cmp byte [buffer],6
    jne fail
    ; Exercise a BDA cursor update after acquiring the table pointer.
    mov ah,02h
    xor bx,bx
    mov dx,0507h
    int 10h
    lds si,[buffer+1]
    cmp word [si],256
    jne fail
    add si,2
    xor bx,bx
.next:
    mov al,[si+bx]
    cmp al,bl
    jne fail
    inc bx
    cmp bx,256
    jb .next
    push cs
    pop ds
    mov dx,passed
    mov ah,9
    int 21h
    mov ax,4c00h
    int 21h
fail:
    push cs
    pop ds
    mov dx,failed
    mov ah,9
    int 21h
    mov ax,4c01h
    int 21h
buffer times 5 db 0
passed db 'NLS_COLLATION_PASS',13,10,'$'
failed db 'NLS_COLLATION_FAIL',13,10,'$'
