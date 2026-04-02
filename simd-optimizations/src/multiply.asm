; <------------------------------------->
; void multiply(float a[256][256], float b[256][256], float c[256][256]);
; [ebp + 8]  -> a matrix base pointer
; [ebp + 12] -> b matrix base pointer
; [ebp + 16] -> c matrix base pointer
; note: loop order is i-k-j for optimal cache hits
; <------------------------------------->
section .text
    global multiply

multiply:
    push ebp
    mov ebp, esp
    push ebx
    push esi
    push edi

    mov esi, [ebp + 8]   ; esi = base a
    mov edi, [ebp + 12]  ; edi = base b
    mov ebx, [ebp + 16]  ; ebx = base c

    ; <--- zero out c matrix --->
    xorps xmm0, xmm0     ; xmm0 = [0, 0, 0, 0]
    mov edx, ebx         
    mov ecx, 256*256/16  ; 16 floats per iteration (4096 loops)
    
.zero_loop:
    movups [edx], xmm0      ; 0..3
    movups [edx+16], xmm0   ; 4..7
    movups [edx+32], xmm0   ; 8..11
    movups [edx+48], xmm0   ; 12..15
    add edx, 64             ; shift by 16 floats (64 bytes)
    dec ecx
    jnz .zero_loop

    xor eax, eax         ; eax = i counter (0..255)

.loop_i:
    cmp eax, 256
    je .end

    xor ecx, ecx         ; ecx = k counter (0..255)
    
.loop_k:
    cmp ecx, 256
    je .next_i

    ; load a[i][k]
    movss xmm0, [esi + ecx*4] 
    
    ; check if a[i][k] is zero (skip row calculation if true)
    mov edx, [esi + ecx*4]
    test edx, edx
    jz .skip_k          

    ; broadcast a[i][k] across all 4 channels
    shufps xmm0, xmm0, 0 

    ; calc b[k] row address: base_b + (k * 1024 bytes)
    mov edx, ecx
    shl edx, 10         
    add edx, edi        ; edx = b[k] pointer
    
    push ecx            ; save k counter to free up ecx for j
    xor ecx, ecx        ; ecx = j byte offset (0..1024)

.loop_j:
    ; process 16 floats at once (loop unrolled 4x)
    
    ; --- block 1 (j...j+3) ---
    movups xmm1, [edx + ecx]      ; load b[k][j]
    mulps xmm1, xmm0              ; a[i][k] * b[k][j]
    movups xmm2, [ebx + ecx]      ; load c[i][j]
    addps xmm2, xmm1              ; c += result
    movups [ebx + ecx], xmm2      ; save c
    
    ; --- block 2 (j+4...j+7) ---
    movups xmm3, [edx + ecx + 16] 
    mulps xmm3, xmm0              
    movups xmm4, [ebx + ecx + 16] 
    addps xmm4, xmm3              
    movups [ebx + ecx + 16], xmm4 

    ; --- block 3 (j+8...j+11) ---
    movups xmm1, [edx + ecx + 32]
    mulps xmm1, xmm0
    movups xmm2, [ebx + ecx + 32]
    addps xmm2, xmm1
    movups [ebx + ecx + 32], xmm2

    ; --- block 4 (j+12...j+15) ---
    movups xmm3, [edx + ecx + 48]
    mulps xmm3, xmm0
    movups xmm4, [ebx + ecx + 48]
    addps xmm4, xmm3
    movups [ebx + ecx + 48], xmm4

    add ecx, 64         ; shift by 16 floats
    cmp ecx, 1024       ; end of row?
    jl .loop_j

    pop ecx             ; restore k counter

.skip_k:
    inc ecx
    jmp .loop_k

.next_i:
    ; move a and c base pointers to the next row (+1024 bytes)
    add esi, 1024
    add ebx, 1024
    
    inc eax
    jmp .loop_i

.end:
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret
