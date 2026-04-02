; <------------------------------------->
; void compute_gradient(float* grad, float* data, int n, float scale);
; rdi -> *grad (output 2d array)
; rsi -> *data (input 2d array)
; rdx -> n (row width)
; xmm0 -> scale
;
; grad[i] = scale * sqrt( (data[i+1] - data[i-1])^2 + (data[i+N] - data[i-N])^2 )
; note: 2d array is linear in memory. left shift by n bits == multiply by 2^n.
; <------------------------------------->
section .text
    global compute_gradient

compute_gradient:
    mov r9, rdx         
    shl r9, 2           ; r9 = n * 4 (bytes per row)
    
    ; calculate base addresses for adjacent rows
    mov r10, rsi
    sub r10, r9         ; r10 = data - (n*4) -> top row pointer
    
    mov r11, rsi
    add r11, r9         ; r11 = data + (n*4) -> bottom row pointer

    ; loop boundary (n-2 elements, 4 bytes each)
    mov r8, rdx
    sub r8, 2
    shl r8, 2           ; r8 = (n-2) * 4

    xor rcx, rcx        ; i = 0

    ; broadcast scale factor across all 4 channels of xmm5
    movaps xmm5, xmm0
    shufps xmm5, xmm5, 0

.loop_sse:
    ; check if at least 16 bytes (4 floats) remain
    mov rax, r8
    sub rax, rcx
    cmp rax, 16
    jl .loop_scalar

    ; load left and right neighbors
    movups xmm1, [rsi + rcx + 4]    ; data[i + 1] (right)
    movups xmm2, [rsi + rcx - 4]    ; data[i - 1] (left)
    
    ; load top and bottom neighbors
    movups xmm3, [r11 + rcx]        ; data[i + n] (bottom)
    movups xmm4, [r10 + rcx]        ; data[i - n] (top)

    ; calculations
    subps xmm1, xmm2                ; (right - left)
    mulps xmm1, xmm1                ; (right - left)^2

    subps xmm3, xmm4                ; (bottom - top)
    mulps xmm3, xmm3                ; (bottom - top)^2

    addps xmm1, xmm3                ; sum of squares
    sqrtps xmm1, xmm1               ; square root
    
    mulps xmm1, xmm5                ; result * scale

    movups [rdi + rcx], xmm1        ; save 4 floats to grad array

    add rcx, 16
    jmp .loop_sse

.loop_scalar:
    ; process remaining floats one by one (tail handling)
    cmp rcx, r8
    jge .end

    movss xmm1, [rsi + rcx + 4]
    subss xmm1, [rsi + rcx - 4]
    mulss xmm1, xmm1

    movss xmm2, [r11 + rcx]
    subss xmm2, [r10 + rcx]
    mulss xmm2, xmm2

    addss xmm1, xmm2
    sqrtss xmm1, xmm1
    mulss xmm1, xmm5

    movss [rdi + rcx], xmm1

    add rcx, 4
    jmp .loop_scalar

.end:
    ret
