default rel
bits 64

segment .data
    c_4_0 dq 4.0

segment .text
global MandelbrotCount_Asm

MandelbrotCount_Asm:
; ecx: maxCount
; xmm1: x
; xmm2: y

; eax: return value up to maxCount
; xmm0: scratchpad
; xmm3: zx (current x)
; xmm4: zy (current y)
; xmm5: zx2 (current x squared)

; Must be preserved by callee
; xmm6: zy2 (current y squared)
; xmm7: 4.0d constant

; Optimizatons:
; movaps is faster than movsd
; interleave operations to allow for parallel execution
; doing this is almost as fast as the compiler optimizations
; the compiler further unrolls the loop into chunks of 8 steps

    sub rsp, 40
    movaps [rsp], xmm6
    movaps [rsp+16], xmm7
    movsd xmm7, [c_4_0]
    mov eax, ecx

; establish initial data
    movaps xmm3, xmm1
    movaps xmm4, xmm2

nextStep:

; calculate squares
    movaps xmm5, xmm3
    movaps xmm6, xmm4
    mulsd xmm5, xmm3
    mulsd xmm6, xmm4

; calculate abs value squared
    movaps xmm0, xmm5
    addsd xmm0, xmm6

; test for escape against 4.0
    comisd xmm7, xmm0
    jb escaped

; zy = zy * zx * 2 + y
; zx = zx2 - zy2 + x
    mulsd xmm4, xmm3    ; zy *= zx 
    addsd xmm4, xmm4    ; zy *= 2
    movaps xmm3, xmm5   ; zx = zx2
    subsd xmm3, xmm6    ; zx -= zy2
    addsd xmm4, xmm2    ; zy += y
    addsd xmm3, xmm1    ; zx += x

    loop nextStep

escaped:
    sub eax, ecx
    
    movaps xmm7, [rsp+16]
    movaps xmm6, [rsp]
    add rsp, 40
    ret
