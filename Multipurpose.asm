;-------------------------------------------Assembly Based Multipurpose Utility Application-----------------------------------------
.model small
.stack 100h

.data
;---------------------------
; MAIN MENU MESSAGES
;---------------------------
menu_msg db '--- Multi-Purpose Utility Application ---',0Dh,0Ah,'$'
menu_options db '1. Arithmetic',0Dh,0Ah,'2. Logical',0Dh,0Ah,'3. Conversion',0Dh,0Ah,'4. String',0Dh,0Ah,'5. Exit',0Dh,0Ah,'$'
choice_msg db 0Dh,0Ah,'Enter your choice (1-5): $'
invalid_msg db 0Dh,0Ah,'Invalid choice! Try again.',0Dh,0Ah,'$'

;---------------------------
; ARITHMETIC MODULE VARIABLES
;---------------------------
num1_msg db 0Dh,0Ah,'Enter first number (0-99): $'
num2_msg db 0Dh,0Ah,'Enter second number (0-99): $'
op_msg   db 0Dh,0Ah,'Enter operation (+ - * /): $'
result dw ?
sign_flag db 0
result_msg db 0Dh,0Ah,'Result: $'
div0_msg db 0Dh,0Ah,'Error: Division by zero!',0Dh,0Ah,'$'
small_div_msg db 13,10
              db "Note: Dividend is smaller than divisor, result will be 0.$"
newline db 0Dh,0Ah,'$'

;---------------------------
; LOGICAL MODULE VARIABLES
;---------------------------
log_num1_msg db 0Dh,0Ah,'Enter first number (0-99): $'
log_num2_msg db 0Dh,0Ah,'Enter second number (0-99): $'
log_op_msg db 0Dh,0Ah,'Enter logical operation (& | ^): $'

;---------------------------
; CONVERSION MODULE VARIABLES
;---------------------------
conv_msg db 0Dh,0Ah,'--- Conversion Module ---',0Dh,0Ah,'$'
conv_menu_msg db 0Dh,0Ah,'1. Decimal to Binary',0Dh,0Ah,'2. Decimal to Hexadecimal',0Dh,0Ah,'3. Back to Main Menu',0Dh,0Ah,'Enter choice: $'
conv_num_msg db 0Dh,0Ah,'Enter a number (0-99): $'
bin_msg db 0Dh,0Ah,'Binary: $'
hex_msg db 0Dh,0Ah,'Hexadecimal: $'

;---------------------------
; STRING MODULE VARIABLES
;---------------------------
enter_str_msg db 0Dh,0Ah,'Enter a string: $'
str_menu_msg db 0Dh,0Ah,'1. Display String'
             db 0Dh,0Ah,'2. String Length'
             db 0Dh,0Ah,'3. Reverse String'
             db 0Dh,0Ah,'4. Back to Main Menu'
             db 0Dh,0Ah,'Enter choice: $'
len_msg db 0Dh,0Ah,'Length: $'
rev_msg db 0Dh,0Ah,'Reversed string: $'

str_buffer db 99           ; maximum length
str_actual_len db ?        ; actual length returned by DOS
str_data db 99 dup(0)      ; string data (up to 99 characters)

;---------------------------
.code
main proc
    mov ax,@data
    mov ds,ax

MainMenu:
    lea dx,menu_msg
    mov ah,09h
    int 21h

    lea dx,menu_options
    mov ah,09h
    int 21h

    lea dx,choice_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    sub al,'0'

    cmp al,1
    je Arithmetic_Module
    cmp al,2
    je Logical_Module
    cmp al,3
    je Conversion_Module
    cmp al,4
    je String_Module
    cmp al,5
    je Exit_Program

    lea dx,invalid_msg
    mov ah,09h
    int 21h
    jmp MainMenu

;============================
; ARITHMETIC MODULE
;============================
Arithmetic_Module:
    lea dx,num1_msg
    mov ah,09h
    int 21h
    call Read_Number
    mov cl,al

    lea dx,num2_msg
    mov ah,09h
    int 21h
    call Read_Number
    mov ch,al

    lea dx,op_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h

    cmp al,'+'
    je ADD
    cmp al,'-'
    je SUB
    cmp al,'*'
    je MUL_OP
    cmp al,'/'
    je DIV_OP
    jmp MainMenu

ADD:
    mov sign_flag,0
    mov al,cl
    add al,ch
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT

SUB:
    mov sign_flag,0
    mov al,cl
    cmp al,ch
    jae SUB_OK
    mov sign_flag,1
    mov al,ch
    sub al,cl
    jmp STORE_SUB
SUB_OK:
    sub al,ch
STORE_SUB:
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT

MUL_OP:
    mov sign_flag,0
    mov al,cl
    mul ch
    mov result,ax
    jmp DISPLAY_RESULT

DIV_OP:
    cmp ch,0
    je DIV_ERR
    
    cmp cl,ch
    jb SMALL_DIV_WARN
    
    mov ah,0
    mov al,cl
    div ch
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT
    
SMALL_DIV_WARN:
    lea dx,small_div_msg
    mov ah,09h
    int 21h

    mov ah,0
    mov al,cl
    div ch
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT    

DIV_ERR:
    lea dx,div0_msg
    mov ah,09h
    int 21h
    jmp MainMenu

DISPLAY_RESULT:
    lea dx,result_msg
    mov ah,09h
    int 21h

    cmp sign_flag,1
    jne PRINT_NUM
    mov dl,'-'
    mov ah,02h
    int 21h

PRINT_NUM:
    mov ax,result
    mov bx,10
    xor cx,cx
DIG_LOOP:
    xor dx,dx
    div bx
    push dx
    inc cx
    cmp ax,0
    jne DIG_LOOP
PRINT_LOOP:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop PRINT_LOOP

    lea dx,newline
    mov ah,09h
    int 21h
    jmp MainMenu

;============================
; LOGICAL MODULE
;============================
Logical_Module:
    lea dx,log_num1_msg
    mov ah,09h
    int 21h
    call Read_Number
    mov cl,al

    lea dx,log_num2_msg
    mov ah,09h
    int 21h
    call Read_Number
    mov ch,al

    lea dx,log_op_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h

    cmp al,'&'
    je LOG_AND
    cmp al,'|'
    je LOG_OR
    cmp al,'^'
    je LOG_XOR
    jmp MainMenu

LOG_AND:
    mov al,cl
    and al,ch
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT

LOG_OR:
    mov al,cl
    or al,ch
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT

LOG_XOR:
    mov al,cl
    xor al,ch
    mov ah,0
    mov result,ax
    jmp DISPLAY_RESULT

;============================
; CONVERSION MODULE
;============================
Conversion_Module:
    lea dx,conv_msg
    mov ah,09h
    int 21h

Conv_Menu:
    lea dx,conv_menu_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    sub al,'0'

    cmp al,1
    je DEC_TO_BIN
    cmp al,2
    je DEC_TO_HEX
    cmp al,3
    je MainMenu
    jmp Conv_Menu

;----------------------------
; DECIMAL TO BINARY
;----------------------------
DEC_TO_BIN:
    lea dx,conv_num_msg
    mov ah,09h
    int 21h

    call Read_Number
    mov bl,al           ; SAVE NUMBER IMMEDIATELY!

    lea dx,bin_msg
    mov ah,09h
    int 21h

    mov cl,8            ; 8 bits to print
    mov ch,10000000b    ; bit mask starting at MSB

BIN_LOOP:
    test bl,ch          ; test if bit is set (doesn't modify BL)
    jz PRINT_0          ; if zero, print '0'
    mov dl,'1'
    jmp PRINT_B
PRINT_0:
    mov dl,'0'
PRINT_B:
    mov ah,02h
    int 21h
    
    shr ch,1            ; shift mask right to test next bit
    dec cl
    jnz BIN_LOOP

    lea dx,newline
    mov ah,09h
    int 21h
    jmp Conv_Menu

;----------------------------
; DECIMAL TO HEXADECIMAL
;----------------------------
DEC_TO_HEX:
    lea dx,conv_num_msg
    mov ah,09h
    int 21h

    call Read_Number
    mov bl,al           ; SAVE NUMBER IMMEDIATELY!

    lea dx,hex_msg
    mov ah,09h
    int 21h

    ; High nibble (upper 4 bits)
    mov al,bl
    mov cl,4
    shr al,cl           ; shift right 4 bits
    cmp al,9
    jbe HEX_H_OK
    add al,7            ; convert 10-15 to A-F
HEX_H_OK:
    add al,'0'
    mov dl,al
    mov ah,02h
    int 21h

    ; Low nibble (lower 4 bits)
    mov al,bl
    and al,0Fh          ; mask to get lower 4 bits
    cmp al,9
    jbe HEX_L_OK
    add al,7            ; convert 10-15 to A-F
HEX_L_OK:
    add al,'0'
    mov dl,al
    mov ah,02h
    int 21h

    lea dx,newline
    mov ah,09h
    int 21h
    jmp Conv_Menu

;============================
; STRING MODULE
;============================
String_Module:
    lea dx,enter_str_msg
    mov ah,09h
    int 21h

    lea dx,str_buffer      ; point to buffer structure
    mov ah,0Ah
    int 21h

String_Menu:
    lea dx,str_menu_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    sub al,'0'

    cmp al,1
    je DISP_STR
    cmp al,2
    je STRING_LENGTH_LABEL
    cmp al,3
    je REV_STR
    cmp al,4
    je MainMenu
    jmp String_Menu

;----------------------------
; DISPLAY STRING
;----------------------------
DISP_STR:
    lea dx,newline
    mov ah,09h
    int 21h
    
    ; Check if string is empty
    cmp str_actual_len,0
    je DISP_DONE
    
    mov cl,str_actual_len
    mov ch,0
    lea si,str_data
DISP_LOOP:
    mov dl,[si]
    mov ah,02h
    int 21h
    inc si
    dec cl
    jnz DISP_LOOP
    
DISP_DONE:
    lea dx,newline
    mov ah,09h
    int 21h
    jmp String_Menu

;----------------------------
; STRING LENGTH
;----------------------------
STRING_LENGTH_LABEL:
    lea dx,len_msg
    mov ah,09h
    int 21h

    mov al,str_actual_len
    mov ah,0
    mov bx,10
    xor cx,cx
DIG_LOOP_LEN:
    xor dx,dx
    div bx
    push dx
    inc cx
    cmp ax,0
    jne DIG_LOOP_LEN
PRINT_LOOP_LEN:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop PRINT_LOOP_LEN

    lea dx,newline
    mov ah,09h
    int 21h
    jmp String_Menu

;----------------------------
; REVERSE STRING
;----------------------------
REV_STR:
    lea dx,rev_msg
    mov ah,09h
    int 21h
    
    ; Check if string is empty
    cmp str_actual_len,0
    je REV_DONE
    
    mov cl,str_actual_len
    mov ch,0
    lea si,str_data
    add si,cx
    dec si
REV_LOOP:
    mov dl,[si]
    mov ah,02h
    int 21h
    dec si
    dec cl
    jnz REV_LOOP

REV_DONE:
    lea dx,newline
    mov ah,09h
    int 21h
    jmp String_Menu

;============================
; EXIT PROGRAM
;============================
Exit_Program:
    mov ah,4Ch
    int 21h
                  
main endp

;============================
; READ_NUMBER PROCEDURE
; Reads a 2-digit number (0-99)
; Returns: AL = number entered
; Preserves: BX, CX, DX
;============================
Read_Number proc
    push bx             ; preserve all registers
    push cx
    push dx
    
    mov ah,01h
    int 21h             ; read first character
    cmp al,0Dh          ; check if Enter pressed
    je RETURN_ZERO
    sub al,'0'          ; convert ASCII to number
    mov bl,al           ; store first digit in BL

    mov ah,01h
    int 21h             ; read second character
    cmp al,0Dh          ; is it Enter?
    je ONE_DIGIT
    
    sub al,'0'          ; convert ASCII to number
    mov bh,al           ; store second digit in BH
    
    ; Calculate: BL*10 + BH
    mov al,bl
    mov dl,10           ; use DL for multiplication (we preserved it)
    mul dl              ; AX = BL * 10
    add al,bh           ; AL = (BL*10) + BH
    
    pop dx              ; restore all registers
    pop cx
    pop bx
    ret

ONE_DIGIT:
    mov al,bl
    pop dx              ; restore all registers
    pop cx
    pop bx
    ret

RETURN_ZERO:
    mov al,0
    pop dx              ; restore all registers
    pop cx
    pop bx
    ret
Read_Number endp

end main