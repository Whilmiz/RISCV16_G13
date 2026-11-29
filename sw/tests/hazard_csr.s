.text
# G13 / T13 -- hazard_csr.s : CSR read result used immediately (CSR-use bubble), at distance 2, on rs1 and on rs2
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    addi x1,  x0, 37
    csrrw x2, 0x340, x1        # mscratch: old value 0; write data from the previous ADDI
    add  x3,  x2, x1           # CSR result used immediately            -> 37
    csrrs x4, 0x340, x0        # read without write                     -> 37
    add  x5,  x4, x1           #                                         -> 74
    addi x6,  x0, 5
    csrrw x7, 0x340, x6        # returns 37, writes 5
    add  x8,  x7, x6           #                                         -> 42
    csrrs x9, 0x340, x0        # read straight after the write          -> 5
    csrrs x10, 0x340, x0
    addi x12, x0, 1
    add  x13, x10, x12         # CSR result used at distance 2          -> 6
    csrrs x1, 0x340, x0
    add  x12, x13, x1          # CSR result on rs2                       -> 11
    addi x6,  x0, 9
    csrrw x0, 0x340, x6
    csrrs x1, 0x340, x0        # CSR write then read                    -> 9
    addi x6,  x0, 1
    csrrc x10, 0x340, x6       # returns 9, clears bit 0
    csrrs x6, 0x340, x0        #                                         -> 8
    # Check 1: csrrw returns old mscratch == 0
    li   x11, 0x0000
    bne  x2, x11, fail_1
    # Check 2: CSR result used immediately == 37
    li   x11, 0x0025
    bne  x3, x11, fail_2
    # Check 3: csrrs read == 37
    li   x11, 0x0025
    bne  x4, x11, fail_3
    # Check 4: CSR use after bubble == 74
    li   x11, 0x004A
    bne  x5, x11, fail_4
    # Check 5: csrrw returns old == 37
    li   x11, 0x0025
    bne  x7, x11, fail_5
    # Check 6: ADD after CSR == 42
    li   x11, 0x002A
    bne  x8, x11, fail_6
    # Check 7: read after write == 5
    li   x11, 0x0005
    bne  x9, x11, fail_7
    # Check 8: CSR result at distance 2 == 6
    li   x11, 0x0006
    bne  x13, x11, fail_8
    # Check 9: CSR result on rs2 == 11
    li   x11, 0x000B
    bne  x12, x11, fail_9
    # Check 10: write then read == 9
    li   x11, 0x0009
    bne  x1, x11, fail_10
    # Check 11: csrrc returns old == 9
    li   x11, 0x0009
    bne  x10, x11, fail_11
    # Check 12: csrrc cleared bit 0 == 8
    li   x11, 0x0008
    bne  x6, x11, fail_12
pass:
    li   x14, 0x600D
    sh   x14, 0(x15)
stop:
    jal  x0, stop
fail_1:
    li   x14, 0xBAD1
    sh   x14, 0(x15)
    jal  x0, stop
fail_2:
    li   x14, 0xBAD2
    sh   x14, 0(x15)
    jal  x0, stop
fail_3:
    li   x14, 0xBAD3
    sh   x14, 0(x15)
    jal  x0, stop
fail_4:
    li   x14, 0xBAD4
    sh   x14, 0(x15)
    jal  x0, stop
fail_5:
    li   x14, 0xBAD5
    sh   x14, 0(x15)
    jal  x0, stop
fail_6:
    li   x14, 0xBAD6
    sh   x14, 0(x15)
    jal  x0, stop
fail_7:
    li   x14, 0xBAD7
    sh   x14, 0(x15)
    jal  x0, stop
fail_8:
    li   x14, 0xBAD8
    sh   x14, 0(x15)
    jal  x0, stop
fail_9:
    li   x14, 0xBAD9
    sh   x14, 0(x15)
    jal  x0, stop
fail_10:
    li   x14, 0xBADA
    sh   x14, 0(x15)
    jal  x0, stop
fail_11:
    li   x14, 0xBADB
    sh   x14, 0(x15)
    jal  x0, stop
fail_12:
    li   x14, 0xBADC
    sh   x14, 0(x15)
    jal  x0, stop
