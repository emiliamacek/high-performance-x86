; pointers: esi -> source, edi -> destination
; DF -> direction flag
; CLD -> clear direction flag: DF = 0 (auto-increment esi/edi, move forward)
; STD -> set direction flag: DF = 1 (auto-decrement esi/edi, move backward)

; LODS -> load string (reads from [esi] to al/ax/eax, updates esi)
; STOS -> store string (writes from al/ax/eax to [edi], updates edi)
; MOVS -> move string (copies from [esi] to [edi], updates both)

; bigint object -> large number
; stored in binary, cut into 32-bit chunks
; each chunk = unsigned int in the dynamically allocated 'data' array
section .text

    ; exported functions (snake_case mangled names)
    global _Z6rotatehi                       
    global _Z6rotateji                       
    global _Z10copy_arrayPjS_j               
    global _Z10zero_arrayPjj                 
    
    global _ZN6BigInt3addEj                  
    global _ZN6BigInt8multiplyEj             
    global _ZN6BigInt21divide_with_remainderEj 
    
    global _ZplRK6BigIntS1_                  
    global _ZmiRK6BigIntS1_                  
    
    ; external c++ constructor
    extern _ZN6BigIntC1Ej                    

; <------------------------------------->
; rotate bits of x to the left by n positions
; <------------------------------------->
_Z6rotatehi:
    ; rdi -> x (char), rsi -> n (shift count)
    mov rax, rdi        
    mov rcx, rsi        
    rol al, cl          ; 8-bit rotate
    ret

_Z6rotateji:
    ; rdi -> x (int), rsi -> n (shift count)
    mov rax, rdi        
    mov rcx, rsi        
    rol eax, cl         ; 32-bit rotate
    ret

; <------------------------------------->
; void copy_array(unsigned int * dest, unsigned int * src, unsigned int n)
; rdi -> dest, rsi -> src, rdx -> count (n)
; <------------------------------------->
_Z10copy_arrayPjS_j:
    mov ecx, edx
    test ecx, ecx       ; ecx ?= 0
    jz .done_copy
    cld                 ; ESI++, EDI++
    rep movsd           ; repeat while ecx > 0
.done_copy:
    ret

; <------------------------------------->
; void zero_array(unsigned int * arr, unsigned int n)
; rdi -> arr, rsi -> count (n)
; <------------------------------------->
_Z10zero_arrayPjj:
    mov ecx, esi
    test ecx, ecx
    jz .done_zero
    xor eax, eax        ; eax = 0
    cld                 
    rep stosd           
.done_zero:
    ret

; <------------------------------------->
; int BigInt::add(unsigned int n)
; rdi -> this pointer
; rsi -> n (number to add)
; ret 1 -> overflow
; ret 0 -> ok
; <------------------------------------->
_ZN6BigInt3addEj:
    mov ecx, [rdi]      ; ecx = this->size
    mov r8, [rdi + 8]   ; r8 = this->data

    ; add n to the first chunk
    add dword [r8], esi 
    jnc .return_ok      ; if no carry, we are done

    add r8, 4           
    dec rcx             

.carry_loop:
    test rcx, rcx       
    jz .return_overflow 

    add dword [r8], 1   ; propagate the carry
    jnc .return_ok      

    add r8, 4           
    dec rcx             
    jmp .carry_loop     

.return_overflow:
    mov eax, 1
    ret

.return_ok:
    xor eax, eax        
    ret

; <------------------------------------->
; int BigInt::multiply(unsigned int n)
; rdi -> this pointer
; rsi -> n (number to multiply)
; ret 1 -> overflow
; ret 0 -> ok
; <------------------------------------->
_ZN6BigInt8multiplyEj:
    mov ecx, [rdi]
    mov r8, [rdi + 8]
    xor r10d, r10d      ; r10d = carry

.mul_loop:
    mov eax, [r8]       
    mul esi             ; eax * esi -> result in edx:eax

    add eax, r10d       ; add old carry
    adc edx, 0          ; add new carry to high part

    mov [r8], eax       ; save to array
    mov r10d, edx       ; new carry = high part

    add r8, 4           
    dec rcx             
    jnz .mul_loop       

    test r10d, r10d     
    jnz .return_overflow

    xor eax, eax
    ret

.return_overflow:
    mov eax, 1
    ret

; <------------------------------------->
; int BigInt::divide_with_remainder(unsigned int n)
; rdi -> this pointer
; rsi -> n (number to divide by)
; ret -> remainder
; <------------------------------------->
_ZN6BigInt21divide_with_remainderEj:
    mov ecx, [rdi]
    mov r8, [rdi + 8]

    dec ecx
    xor edx, edx        ; reszta = 0
    
    lea r9, [r8 + rcx * 4] ; start from last element

.div_loop:
    mov eax, [r9]       
    div esi             ; edx:eax / esi -> eax=wynik, edx=nowa reszta

    mov [r9], eax       ; save back
    sub r9, 4           
    
    dec rcx             
    jns .div_loop       
    
    mov eax, edx        
    ret

; <------------------------------------->
; BigInt operator+(const BigInt & a, const BigInt & b)
; rdi -> return object address (hidden pointer)
; rsi -> pointer to a
; rdx -> pointer to b
; ret -> rax (return object address)
; <------------------------------------->
_ZplRK6BigIntS1_:
    enter 0,0
    
    ; preserve callee-saved registers before calling c++
    push r12
    push r13
    push r14

    mov r12, rdi        ; r12 = return object address
    mov r13, rsi        ; r13 = &a
    mov r14, rdx        ; r14 = &b

    mov esi, [r13]      ; esi = a.size
    mov rdi, r12        ; rdi = return object address
    call _ZN6BigIntC1Ej ; call BigInt(size) on return address

    mov r8, [r12 + 8]   ; r8 = wynik->data
    mov r9, [r13 + 8]   ; r9 = a->data
    mov r10, [r14 + 8]  ; r10 = b->data
    mov ecx, [r13]      

    xor r11d, r11d      ; index = 0 (and clear CF)
.loop_add:
    mov eax, [r9 + r11*4]       
    adc eax, [r10 + r11*4]      ; eax = a[i] + b[i] + CF
    mov [r8 + r11*4], eax       

    inc r11d                    ; inc/dec don't change CF
    dec ecx                     
    jnz .loop_add

    mov rax, r12        ; ret rax

    pop r14
    pop r13
    pop r12
    leave
    ret

; <------------------------------------->
; BigInt operator-(const BigInt & a, const BigInt & b)
; rdi -> return object address
; rsi -> pointer to a
; rdx -> pointer to b
; ret -> rax (return object address)
; <------------------------------------->
_ZmiRK6BigIntS1_:
    enter 0,0
    
    push r12
    push r13
    push r14

    mov r12, rdi        
    mov r13, rsi        
    mov r14, rdx        

    mov esi, [r13]      
    mov rdi, r12        
    call _ZN6BigIntC1Ej 

    mov r8, [r12 + 8]   
    mov r9, [r13 + 8]   
    mov r10, [r14 + 8]  
    mov ecx, [r13]      

    xor r11d, r11d      
.loop_sub:
    mov eax, [r9 + r11 * 4]      
    sbb eax, [r10 + r11 * 4]     ; eax = a[i] - b[i] - CF (borrow)
    mov [r8 + r11 * 4], eax      

    inc r11d 
    dec ecx  
    jnz .loop_sub

    mov rax, r12        

    pop r14
    pop r13
    pop r12
    leave
    ret
