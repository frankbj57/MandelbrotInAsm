default rel
bits 64

segment .data
    c_4_0 dq 4.0

segment .text
global MandelbrotCount_Asm

MandelbrotCount_Asm:
; Adjusted for Linux ABI
; All xmm registers are free to use
; edi: maxCount
; xmm0: x
; xmm1: y

; eax: return value up to maxCount
; xmm8: scratchpad
; xmm3: zx (current x)
; xmm4: zy (current y)
; xmm5: zx2 (current x squared)

; xmm6: zy2 (current y squared)
; xmm7: 4.0d constant

; Optimizatons:
; movaps is faster than movsd
; interleave operations to allow for parallel execution
; doing this is almost as fast as the compiler optimizations
; the compiler further unrolls the loop into chunks of 8 steps

    movsd xmm7, [c_4_0]
    mov eax, edi        ; Prepare return value
    mov ecx, edi        ; Prepare loop register

; establish initial data
    movaps xmm3, xmm0
    movaps xmm4, xmm1

nextStep:

; calculate squares
    movaps xmm5, xmm3
    movaps xmm6, xmm4
    mulsd xmm5, xmm3
    mulsd xmm6, xmm4

; calculate abs value squared
    movaps xmm8, xmm5
    addsd xmm8, xmm6

; test for escape against 4.0
    comisd xmm7, xmm8
    jb escaped

; zy = zy * zx * 2 + y
; zx = zx2 - zy2 + x
    mulsd xmm4, xmm3    ; zy *= zx 
    addsd xmm4, xmm4    ; zy *= 2
    movaps xmm3, xmm5   ; zx = zx2
    subsd xmm3, xmm6    ; zx -= zy2
    addsd xmm4, xmm1    ; zy += y
    addsd xmm3, xmm0    ; zx += x

    loop nextStep       ; Uses ecx

escaped:
    sub eax, ecx        ; Adjust return value with remaining count of loop register
    
    ret
