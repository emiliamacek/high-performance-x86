; <------------------------------------->
; void compute_sse(float * result, float *a, float *b, float x, int n)
; [ebp + 8]  -> *result
; [ebp + 12] -> *a
; [ebp + 16] -> *b
; [ebp + 20] -> x
; [ebp + 24] -> n
; <------------------------------------->
section .text
    global compute_sse

compute_sse:
    push ebp
    mov ebp, esp
    push ebx
    push edi
    push esi

    mov eax, [ebp + 8]  ; eax = *result
    mov edi, [ebp + 12] ; edi = *a
    mov esi, [ebp + 16] ; esi = *b
    mov ecx, [ebp + 24] ; ecx = n

    ; <--- prepare constants --->
    ; xmm7 = [x, x, x, x]
    vmovss xmm7, [ebp + 20]
    vshufps xmm7, xmm7, 0

    ; xmm6 = [x^2, x^2, x^2, x^2]
    vmovaps xmm6, xmm7
    vmulps xmm6, xmm6

    ; xmm5 = [1.0, 1.0, 1.0, 1.0]
    mov ebx, 0x3F800000 ; 1.0 in hex
    movd xmm5, ebx
    vshufps xmm5, xmm5, 0

    xor edx, edx        ; i = 0

.vector_loop:
    cmp edx, ecx
    jae .end

    vmovups xmm0, [edi + edx*4] ; xmm0 = a
    vmovups xmm1, [esi + edx*4] ; xmm1 = b

    ; calc both possible denominators
    vsubps xmm2, xmm0, xmm1     ; xmm2 = a - b
    vsubps xmm3, xmm1, xmm0     ; xmm3 = b - a

    ; mask: a < b (condition 1: less-than)
    vcmpps xmm4, xmm0, xmm1, 1  
   
    ; branchless denominator selection
    ; if mask(1) [a<b] -> take b-a (xmm3)
    ; if mask(0) [a>b] -> take a-b (xmm2)
    vblendvps xmm2, xmm2, xmm3, xmm4 

    ; branchless numerator selection
    ; if mask(1) [a<b] -> take a (xmm0)
    ; if mask(0) [a>b] -> take b (xmm1)
    vblendvps xmm3, xmm1, xmm0, xmm4 

    ; perform division
    vdivps xmm3, xmm3, xmm2     ; xmm3 = fraction

    ; check for equality (prevent div by zero logic)
    vcmpps xmm4, xmm0, xmm1, 0  ; mask: a == b
    vblendvps xmm3, xmm3, xmm5, xmm4 ; if equal, replace fraction with 1.0 (xmm5)

    ; final math: result = (fraction * x) + (b * x^2)
    vmulps xmm3, xmm3, xmm7     ; xmm3 = fraction * x
    
    vmovaps xmm4, xmm1          ; copy b
    vmulps xmm4, xmm4, xmm6     ; xmm4 = b * x^2
    
    vaddps xmm3, xmm3, xmm4     ; sum both parts

    vmovups [eax + edx*4], xmm3 ; save to result array

    add edx, 4
    jmp .vector_loop

.end:
    pop esi
    pop edi
    pop ebx
    mov esp, ebp
    pop ebp
    ret
