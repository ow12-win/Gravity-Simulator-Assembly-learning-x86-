; nasm -felf64 gravityproject.asm -o gravityproject.o && ld gravityproject.o -o gravityproject && ./gravityproject
; python testsuite.py gravityproject
; 
; 

%define	BUFFER_CAPACITY			101 ; maximum input size

;######################-BUFFER SECTION-#################################################################################################################################################################
section .bss
	_buffer resb BUFFER_CAPACITY ;this buffer will be used to hold the input string
    _buffer2 resb BUFFER_CAPACITY ; this buffer will be used to double buffer for saving previous positions
    len resq 1 ; len holds the length of the input

 ;########################################################################################################################################################################################

;######################-DATA SECTION-#################################################################################################################################################
section .data
    input_size_FAILmessage db "Input should be smaller than 99 characters." 
    input_message db "Input size is: " 
    newlinechar db 10 ; newline character
    invalid_map_message db "Invalid character: "
    InpSize db "000" ; used to storew input size as a string for printing
;########################################################################################################################################################################################

;#####################-EXECUTABLE CODE SECTION-#################################################################################################################################################
section .text
    global	_start ; "main function"
	global	_read_input ; reads input from stdin
	global	_print_map_function ; general function use to print the map at different points
    global _check_size ; vaildates the inputs size makiung sure its less than 3 digits
    global _map_validity ; vaildates characters in the map making sure its only made of "-" "x" "o"
    global print_input_size ; used to print the input size
    global simulate_rules ; contains the rules logicu
    global step_rules ; used to loop the rules till its done as many executions as the input length
;########################################################################################################################################################################################

;######################-INPUT SIZE VAILIDATION(TASK 1)-#################################################################################################################################################
_check_size:
    
    cmp rax, 101 ; check if the input size is greater than 99 need to uses 101 because if 100 was the max size and i compared againest it 
    ; even the numbers over the limit will be vaild as 100 is the largest size the buffer can store soi an extra one is needed to differentiate

    jb .pass ; jumps to .ok if in vaild range
    
    ;now we pass the jb it means input size too large so exit

    mov rax, 1d 
    mov rdi, 2
    mov rsi, input_size_FAILmessage
    mov rdx, 43
    syscall
    ;code above prints input fail message

    mov rax, 60
    mov rdi, 1
    syscall
    ;exits program with non zero status

.pass: ; prints the input size of the string and returns

    mov rcx, rax
    dec rcx ; rcx holds the input size need to reduce by one to get true value
    mov [len], rcx ; move into the memory as a string so can be printed

    mov rax, 1
    mov rdi, 1
    mov rsi, input_message
    mov rdx, 15
    syscall ; print the input size 

    mov rcx, [len] ; move to rcx to pas into print input size
    call print_input_size

    mov rax, 1
    mov rdi, 1
    mov rsi, newlinechar
    mov rdx, 1
    syscall ; prints newline

    
    mov rcx, [len]
    ret ; return from the function

    
print_input_size:
    ; find how  many digits need printing
    cmp rcx, 0x0A
    jb _printsingledigit
    jmp _printdoubledigit
   

    
_printsingledigit:
  mov byte [InpSize], 0x20
  mov dl, cl
  add dl, 0x30
  mov [InpSize+1], dl
  mov byte [InpSize+2], 0x20
  jmp _endPoint
  ;sets registers up for printing with trailing space at the start

_printdoubledigit:

  mov rdx, 0 
  mov rax, rcx
  mov rbx, 0xA
  div rbx
  add rax, 0x30
  add rdx, 0x30
  mov [InpSize], al
  mov [InpSize+1], dl
  mov byte [InpSize+2], 0x20
  jmp _endPoint
  ;sets registers up for printing with trailing space at the start

    
_endPoint:
    mov [len], rcx   ; saves the valye of rcx to be restored

    mov rax, 1     
    mov rdi, 1   
    mov rsi, InpSize ; referance the adress for printing 
    mov rdx, 0x3
    syscall
    mov rcx, [len] ; restore rcx
    ret
    

_read_input:
	push	rbp ; saves base pointer
	mov		rbp, rsp ; sets base pointer to stack pointer making a new stack frame
	sub		rsp, 16 ; allocates 16 bytes or raw memory
	mov		rbp[-8], rdi ;saves buffer pointer to the stack
	mov		rbp[-16], rsi ;saves the count to the stack
    ;sets syscall for printing
	mov		rax, 0			
	mov		rdi, 0			
	mov		rsi, rbp[-8] ;sets buffer as syscall argument
	mov		rdx, rbp[-16] ; sets byte count to another argument
	syscall

	mov		rsp, rbp
	pop		rbp
    ; returns stack to orginal before the operations
	ret

;####################################################################################################################################################################################


;######################-VAILD CHARACTER CHECK + MAP PRINTING FUNCTION (TASK 2)-#################################################################################################################################################
_print_map_function: ; sets rsi to the map for printing rdi must hold the value of the map before printing
    mov rdx, rsi
    mov rsi, rdi
    mov rax, 1
    mov rdi, 1
    syscall
    ret


_map_validity:
    ; this faction makes sure that the map only contains the vaild character "-", "x", "o" and newline
    
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    ;saving values on the stack?????

    mov rbx, rdi ; adress of input
    mov r12, rsi ; length

.loop:
    ; we will loop through the input string and check if each character is valid

    mov al, [rdi] ; current character held in al
    or al, al ; used to check if we are at the end
    jz .valid_char ; if we manage to reach the end with no errors its passes

    ; each of these checks for a vaild character and if its a match it jmps to .next
    cmp al, 10 
    je .next_char

    cmp al, "-"
    je .next_char

    cmp al, "o"
    je .next_char

    cmp al, "x"
    je .next_char

    ; if we have reached the end here no vaild characters matched so we end
    push rdi ; saves invaild character
    jmp .invalid_char

.next_char:
    inc rdi ;increments to the next character
    jmp .loop

.valid_char:
    ;preparing the paramenters for the print map function
    mov rdi, rbx 
    mov rsi, r12 


    call _print_map_function

    pop r12
    pop rbx
    pop rbp
    ;restores these register values
    ret

.invalid_char:
    pop rbx ; restores

    mov rax, 1
    mov rdi, 2 
    mov rsi, invalid_map_message
    mov rdx, 19 
    syscall
    ;prints the error message (like most other prints)

    mov rax, 1
    mov rdi, 2 
    mov rsi, rbx ; sets rsi to the invaild character to print that i saved to rbx
    mov rdx, 1
    syscall 
    ;prints the invaild character along size the previous message

    mov rax, 1 
    mov rdi, 2 
    mov rsi, newlinechar
    mov rdx, 1 
    syscall
    ;prints a newline


    mov rax, 60 
    mov rdi, 1 ;returning one for an error
    syscall 
    ;used to terminate program

;########################################################################################################################################################################################


;######################-SIMULATION (TASK 3 AND 4)-#################################################################################################################################################
step_rules:
    push rbp
    mov rbp, rsp 
    push r12
    push r13
    push r14
    push rbx
    ;saving register values to the stack





    mov r12, rdi ;i set r12 to the adress of the input string for searching
    mov r13, rsi ;moved length to r13 as a counter for loops
    mov r14, rdx 

.scan_chars:



    cmp r14, 0 ;checks if all characters have been adjusted(base case)
    jle .done

    mov al, [r12] ;sets al to hold current character

    ;checks each potential vaild characters and jumps to next action accordingly
    cmp al, 10 
    je .do_newline_ops
    
    cmp al, "-" 
    je .do_dash_ops

    cmp al, "x" 
    je .do_rock_ops

    ;last case for vaild character is "o" so we just do the operation here
    ;no vlaues need to chnage so we just move to the next
    mov byte [r13], al 
    inc r12 
    inc r13 
    dec r14 
    jmp .scan_chars
    ;redo loop

;no vlaues need to chnage so we just move to the next
.do_newline_ops:
    mov byte [r13], 10
    inc r12 
    inc r13 
    dec r14 
    jmp .scan_chars
    ;redo loop

;no vlaues need to chnage so we just move to the next
.do_dash_ops:
    mov byte [r13], '-'
    inc r12 
    inc r13 
    dec r14 
    jmp .scan_chars
    ;redo loop
    
;rock is the only case where values must change because rocks fall
.do_rock_ops: 
    cmp r14, 1 ;checks if the rock is the last charater in the line
    je .rock_last_char

    mov bl, [r12+1] ;if its not last it sets bl to the next charcter for comparison

    ;checks with of the vaild characters the next charater after the rock is and calls the according function
    cmp bl, "-" 
    je .rock_fall

    cmp bl, 10 
    je .rock_floor_char

    cmp bl, "o"
    je .rock_into_hole 

    ; last option is it being another x in which case it cna stay where it is and we can move on like before
    mov byte [r13], 'x' 
    inc r12 
    inc r13 
    dec r14 
    jmp .scan_chars
.rock_fall: ;swaps the postions of the next character and the rock so it apears to fall then move onto next character
    mov byte [r13], '-' 
    mov byte [r13+1], 'x'
    add r12, 2 
    add r13, 2 
    sub r14, 2 
    jmp .scan_chars
    ;redo the loop moving onto next character

.rock_floor_char:


    mov byte [r13], 'x' 
    mov byte [r13+1], 10 
    add r12, 2 
    add r13, 2 
    sub r14, 2 
    jmp .scan_chars
    ;redo the loop moving onto next character

.rock_into_hole: ;if the next character is hole it falls in and both are set to dashes and move inot the next character
    mov byte [r13], "-" 
    mov byte [r13+1], "-"
    add r12, 2 
    add r13, 2 
    sub r14, 2
    jmp .scan_chars
    ;redo the loop moving onto next character
.rock_last_char: ;the rock is the last thing in the lien if this is called so everything can stay the same
    mov byte [r13], "x"
    inc r12 
    inc r13
    dec r14
    jmp .scan_chars
    ;redo the loop moving onto next character
.done: ;restore register values


    pop rbx
    pop r14
    pop r13
    pop r12
    mov rsp, rbp
    pop rbp
    ret

simulate_rules:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push r15
    push rbx


    ;saving register values onto the stack



    mov r12, rdi ; r12 is set to the adress of the input
    mov r13, _buffer2 ; r13 is set to the ouput string after rule one has been done to be swaped for double buffering
    mov r14, rsi ;length of string for looping





    mov rbx, r12
    xor r15, r15 ; r15 used to track current lines rules have been aplied to

.find_new_line:
    mov al, [rbx] ;al is set to current character
    cmp al, 10 ;checks if we reach the start of a new line
    je .got_new_line ; if it is, we need to apply rule 1 to the current line





    ;increment to move to next character then redo the loop till base case is reached
    inc rbx 
    inc r15
    cmp r15, r14 
    jge .got_new_line
    jmp .find_new_line

.got_new_line: ; set all paraneters for the step rules function
    mov rbx, r15
    dec rbx

.step_loop: ;apply rules to the current line and print the result after each loop
    cmp rbx, 0 ; base case - checks if the whole line has been processed
    je .simulation_exit
    
    ; if not we apply the rules to the line
    ; sets parameters to call step rules
    mov rdi, r12 
    mov rsi, r13 
    mov rdx, r14 
    call step_rules

    ; sets parameters to call printmap since the lines now been processed
    mov rdi, r13 
    mov rsi, r14 
    call _print_map_function


    mov r8, r12
    mov r12, r13
    mov r13, r8
    ; swap the addresses of the input and output strings to prepare for the next iteration 

    dec rbx ;move to next line

    jmp .step_loop
    ;repeat till all line have been reached aka base case is met

.simulation_exit: ; restores the register values
    pop rbx
    pop r15
    pop r14
    pop r13
    pop r12
    mov rsp, rbp
    pop rbp
    ret

;#######################################################################################################################################################################################

_start: ; executes the main logic in cronological order
    xor rax, rax ; makes sure rax is clear
    mov [len], rax ;give len a initial value

    ;set registers to call read input
    mov	 rdi, _buffer
    mov	 rsi, BUFFER_CAPACITY
    call	_read_input

    ;then calls check size as its the next operation
    call _check_size

    mov rbx, rcx
    inc rbx 
    
    or rcx, rcx ; check if the input string is empty


    jz .done ;if rcx is zero it means the input is also zero so we can exit the program right away

    ;sets parameters to call _map_validity as it the next logical step
    mov rdi, _buffer 
    mov rsi, rbx 
    call	_map_validity 
    
    ;now we know the maps vaild we set the register to the address of input and the length and call the cimulate rule fucntion
    mov rdi, _buffer 
    mov rsi, rbx 
    call simulate_rules 

    ;and we are done thank you for reading

.done:
    mov rax, 60
    xor rdi, rdi 
    syscall
