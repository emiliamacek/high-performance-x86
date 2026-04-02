; <------------------------------------->
; void diff(char* out, char* tab, int n)
; rdi -> *out (destination array)
; rsi -> *tab (source array)
; rdx -> n (number of differences to calculate, tab size is n+1)
;
; out[i] = tab[i+1] - tab[i]
; <------------------------------------->
section .text
    global diff

diff:
    xor rcx, rcx                ; i = 0

.loop_sse:
    ; if remaining elements < 16, jump to scalar loop
    mov rax, rdx
    sub rax, rcx
    cmp rax, 16
    jl .loop_scalar

    movups xmm0, [rsi + rcx]     ; load tab[i ... i+15]
    movups xmm1, [rsi + rcx + 1] ; load tab[i+1 ... i+16]

    psubsb xmm1, xmm0            ; packed subtract signed bytes (saturates on underflow)

    movups [rdi + rcx], xmm1     ; save 16 bytes to out array
    
    add rcx, 16
    cmp rcx, rdx
    jl .loop_sse
    
.loop_scalar:
    ; process remaining bytes one by one
    cmp rcx, rdx
    jge .end

    mov al, [rsi + rcx + 1]      ; al = tab[i + 1] 
    mov bl, [rsi + rcx]          ; bl = tab[i]
    sub al, bl
    mov [rdi + rcx], al          ; out[i] = al

    inc rcx
    jmp .loop_scalar
    
.end:
    xor rax, rax
    ret
