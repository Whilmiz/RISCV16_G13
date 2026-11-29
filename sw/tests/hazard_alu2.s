.text
# G13 / T13 -- hazard_alu2.s : distance-2 (WB->EX) and distance-3 (register-file bypass) dependencies
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    addi x1,  x0, 9
    addi x8,  x0, 2
    add  x2,  x1, x0          # distance 2 on rs1 (WB)        -> 9
    addi x3,  x0, 7
    addi x8,  x0, 2
    add  x4,  x0, x3          # distance 2 on rs2 (WB)        -> 7
    addi x5,  x0, 4
    addi x8,  x0, 2
    add  x6,  x5, x5          # distance 2 on both (WB)       -> 8
    addi x1,  x0, 6
    addi x9,  x0, 1
    addi x10, x0, 1
    add  x7,  x1, x0          # distance 3 on rs1 (RF)        -> 6
    addi x3,  x0, 11
    addi x9,  x0, 1
    addi x10, x0, 1
    add  x8,  x0, x3          # distance 3 on rs2 (RF)        -> 11
    addi x5,  x0, 13
    addi x9,  x0, 1
    addi x10, x0, 1
    add  x9,  x5, x5          # distance 3 on both (RF)       -> 26
    # Check 1: rs1 WB == 9
    li   x11, 0x0009
    bne  x2, x11, fail_1
    # Check 2: rs2 WB == 7
    li   x11, 0x0007
    bne  x4, x11, fail_2
    # Check 3: both WB == 8
    li   x11, 0x0008
    bne  x6, x11, fail_3
    # Check 4: rs1 RF bypass == 6
    li   x11, 0x0006
    bne  x7, x11, fail_4
    # Check 5: rs2 RF bypass == 11
    li   x11, 0x000B
    bne  x8, x11, fail_5
    # Check 6: both RF bypass == 26
    li   x11, 0x001A
    bne  x9, x11, fail_6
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
