.data
c_hat:      .byte 0b1110        

codebook:   .byte 0b0000
            .byte 0b1010
            .byte 0b0101
            .byte 0b1111
codebook_len: .word 4           

noise_patterns: 
            .byte 0b0000
            .byte 0b0001
            .byte 0b0010
            .byte 0b0100
            .byte 0b1000
            .byte 0b0011
            .byte 0b0101
            .byte 0b0110
            .byte 0b1001
            .byte 0b1010
noise_len: .word 10             

decoded_word: .byte 0x00

.text
.globl main
main:
    la x5, c_hat
    lb x6, 0(x5)          # x6 = c_hat

    la x8, codebook       # x8 = base address of codebook
    la x9, noise_patterns # x9 = base address of noise patterns

    la x5, codebook_len
    lw x7, 0(x5)          # x7 = number of codewords

    la x5, noise_len
    lw x10, 0(x5)         # x10 = B 

    li x14, 0             # x14 = k

loop:   
    add x12, x9, x14      # x12 = address of noise_patterns[k] 
    lb x12, 0(x12)        # x12 = w_k (this is like a call to NEP since the noise patterns are already stores in memory and don't need generation)

    xor x28, x12, x6      # x28 = w_k xor c_hat = candidate

    addi x10, x28, 0
    jal x1, CMC

    bne x11, x0, match

    addi x14, x14, 1
    beq x14, x10, match
    j loop

end:
    la x13, decoded_word
    lb x11, 0(x13)
    li x10, 1
    ecall   #print the answer (c_grand) (equivalently b_grand) (the printed answer is 15 in decimal since c_grand is 1111 in binary)

    li x10, 10
    ecall  #exit

CMC:
    addi x29, x8, 0       # x29 = pointer to codebook
    li x12, 0             # x12 = index

CMC_loop:
    beq x12, x7, not_found
    lb x13, 0(x29)
    beq x10, x13, found
    addi x29, x29, 1
    addi x12, x12, 1
    j CMC_loop

found:
    li x11, 1
    jr x1

not_found:
    li x11, 0
    jr x1

match:
    la x13, decoded_word
    sb x28, 0(x13)
    j end
