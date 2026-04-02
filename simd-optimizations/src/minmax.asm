; <------------------------------------->
; void minmax(int n, int * tab, int & max, int & min);
; [ebp + 8]  -> n
; [ebp + 12] -> *tab
; [ebp + 16] -> max
; [ebp + 20] -> min
; <------------------------------------->
section .text
    global minmax

minmax:
    push ebp
    mov ebp, esp
    push ebx
    push edi
    push esi

    mov edx, [ebp + 12] ; edx = *tab
    mov ecx, [ebp + 8]  ; ecx = n
    
    mov eax, ecx
    and eax, -4         ; eax = n rounded down to nearest multiple of 4
    
    ; load first 4 elements as baseline
    movdqu xmm0, [edx]  ; xmm0 = current max (4 channels)
    movdqa xmm2, xmm0   ; xmm2 = current min (4 channels)
    
    mov edi, 4          ; start from index 4 

.vector_loop:
    cmp edi, eax
    jae .horizontal_reduction
    
    movdqu xmm1, [edx + edi*4]
    pmaxsd xmm0, xmm1   ; packed max for signed dwords
    pminsd xmm2, xmm1   ; packed min for signed dwords
    
    add edi, 4
    jmp .vector_loop

.horizontal_reduction:
    ; fold xmm0 (max) into itself
    pshufd xmm1, xmm0, 04Eh 
    pmaxsd xmm0, xmm1
    pshufd xmm1, xmm0, 011h 
    pmaxsd xmm0, xmm1
    
    ; fold xmm2 (min) into itself
    pshufd xmm1, xmm2, 04Eh
    pminsd xmm2, xmm1
    pshufd xmm1, xmm2, 011h
    pminsd xmm2, xmm1

.scalar_tail:
    ; process remaining elements if n is not divisible by 4
    cmp edi, ecx
    jae .end
    
    mov ebx, [edx + edi*4]
    movd xmm1, ebx      ; move int from general register to xmm
    pmaxsd xmm0, xmm1
    pminsd xmm2, xmm1
    
    inc edi
    jmp .scalar_tail

.end:
    ; store results back to pointers
    mov eax, [ebp + 16] ; eax = max address
    movd [eax], xmm0    ; save lower 32 bits
    
    mov eax, [ebp + 20] ; eax = min address
    movd [eax], xmm2    ; save lower 32 bits

    pop esi
    pop edi
    pop ebx
    mov esp, ebp
    pop ebp
    ret
