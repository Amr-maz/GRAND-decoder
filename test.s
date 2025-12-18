.data
# Original received (possibly corrupted) codeword: ĉ
c_hat:      .byte 0b1110        

# Codebook (valid codewords)
codebook:   .byte 0b0000
            .byte 0b1010
            .byte 0b0101
            .byte 0b1111
codebook_len: .word 4           # number of codewords

# Noise patterns w (ordered by increasing Hamming weight)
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
noise_len: .word 10             # max number of guesses (B)

# Output decoded codeword 
decoded_word: .byte 0x00

.text
.globl main
main:
    # Load c_hat into x6
    la x5, c_hat
    lb x6, 0(x5)          # x6 = ĉ

    # Load pointers to codebook and noise pattern
    la x8, codebook       # x8 = base of codebook
    la x9, noise_patterns # x9 = base of noise patterns

    # Load lengths
    la x5, codebook_len
    lw x7, 0(x5)          # x7 = number of codewords

    la x5, noise_len
    lw x10, 0(x5)         # x10 = B (abandonment threshold)

    # Initialize loop counter
    li x14, 0             # x11 = guess index (k)

loop:   
    # Load w_k from noise_patterns
    add x12, x9, x14      # x12 = address of noise_patterns[k]
    lb x12, 0(x12)        # x12 = w_k

    # XOR with ĉ to get candidate
    xor x28, x12, x6      # x28 = w_k ⊕ ĉ = candidate

    # Call CMC function (pass candidate in x10, return 1/0 in x11)
    addi x10, x28, 0
    jal x1, CMC

    # If match: store candidate to decoded_word, jump to end
    bne x11, x0, match

    # If not: k++, repeat until k == B
    addi x14, x14, 1
    beq x14, x10, match
    j loop

end:
    la x13, decoded_word
    lb x11, 0(x13)
    li x10, 1
    ecall   #print the answer (c grand)

    li x10, 10
    ecall  #exit

# --------------------------------------
# CMC function (codebook membership check)
# Input:  candidate in x10
# Output: match flag in x11 (1 = match, 0 = no match)
CMC:
    addi x29, x8, 0       # x29 = temp pointer to codebook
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
