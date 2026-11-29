.text
# G13 / T13 -- hazard_md.s : MUL/DIV operands from the previous instruction; result used immediately; back-to-back M ops
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    addi x1,  x0, 6
    addi x2,  x0, 7
    mul  x3,  x1, x2          # operands from MEM (x2) and WB (x1)          -> 42
    add  x4,  x3, x1          # M result used immediately                   -> 48
    mul  x5,  x1, x2          #                                              -> 42
    mul  x6,  x5, x1          # back-to-back M ops, second uses the first   -> 252
    divu x7,  x6, x2          #                                              -> 36
    add  x8,  x7, x1          #                                              -> 42
    remu x9,  x6, x4          # 252 mod 48 (x4 produced earlier)            -> 12
    mul  x10, x9, x1          # M result feeds the next M op                -> 72
    addi x12, x0, -7
    addi x13, x0, 2
    div  x1,  x12, x13        # signed, operands from MEM/WB                -> -3
    rem  x2,  x12, x13        # sign of the dividend                         -> -1
    # Check 1: MUL == 42
    li   x11, 0x002A
    bne  x3, x11, fail_1
    # Check 2: ADD after MUL == 48
    li   x11, 0x0030
    bne  x4, x11, fail_2
    # Check 3: MUL == 42
    li   x11, 0x002A
    bne  x5, x11, fail_3
    # Check 4: MUL after MUL == 252
    li   x11, 0x00FC
    bne  x6, x11, fail_4
    # Check 5: DIVU == 36
    li   x11, 0x0024
    bne  x7, x11, fail_5
    # Check 6: ADD after DIVU == 42
    li   x11, 0x002A
    bne  x8, x11, fail_6
    # Check 7: REMU == 12
    li   x11, 0x000C
    bne  x9, x11, fail_7
    # Check 8: MUL after REMU == 72
    li   x11, 0x0048
    bne  x10, x11, fail_8
    # Check 9: DIV == -3
    li   x11, 0xFFFD
    bne  x1, x11, fail_9
    # Check 10: REM == -1
    li   x11, 0xFFFF
    bne  x2, x11, fail_10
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
