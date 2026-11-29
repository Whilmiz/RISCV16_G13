.text
# G13 / T13 -- hazard_double.s : same rd written by two consecutive instructions: the newer (MEM) value must beat WB
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    li   x12, 0x0100
    addi x13, x0, 119
    sh   x13, 0(x12)          # RAM[0x100] = 0x77
    addi x1,  x0, 3
    addi x1,  x1, 4           # x1 = 7
    add  x2,  x1, x1          # both operands: MEM (7) must win over WB (3)  -> 14
    addi x1,  x0, 5
    addi x1,  x0, 8
    sub  x3,  x1, x2          # rs1: MEM (8) over WB (5)                      -> -6
    addi x1,  x0, 1
    addi x1,  x0, 2
    sub  x4,  x2, x1          # rs2: MEM (2) over WB (1)                      -> 12
    lh   x1,  0(x12)          # older writer is a load (0x77) ...
    addi x1,  x0, 9           # ... newer writer is an ALU op
    add  x5,  x1, x1          #                                               -> 18
    addi x6,  x0, 6
    mul  x7,  x6, x6          # older writer is the M-unit (36) ...
    addi x7,  x0, 1           # ... newer writer is an ALU op
    add  x8,  x7, x7          #                                               -> 2
    # Check 1: both operands double writer == 14
    li   x11, 0x000E
    bne  x2, x11, fail_1
    # Check 2: rs1 double writer == -6
    li   x11, 0xFFFA
    bne  x3, x11, fail_2
    # Check 3: rs2 double writer == 12
    li   x11, 0x000C
    bne  x4, x11, fail_3
    # Check 4: older load / newer ALU == 18
    li   x11, 0x0012
    bne  x5, x11, fail_4
    # Check 5: older MUL / newer ALU == 2
    li   x11, 0x0002
    bne  x8, x11, fail_5
    # Check 6: final x1 == 9
    li   x11, 0x0009
    bne  x1, x11, fail_6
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
