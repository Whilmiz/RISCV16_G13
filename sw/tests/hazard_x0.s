.text
# G13 / T13 -- hazard_x0.s : writes to x0 are never forwarded; x0 always reads zero
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    li   x12, 0x0100
    addi x13, x0, 77
    sh   x13, 0(x12)          # RAM[0x100] = 77: non-zero data that must never reach a reader of x0
    addi x0,  x0, 99
    add  x1,  x0, x0          # (1) ALU write to x0, used at distance 1 (MEM)   -> 0
    addi x0,  x0, 35
    addi x9,  x0, 1
    addi x2,  x0, 0           # (2) distance 2 (WB)                              -> 0
    addi x3,  x0, 7
    addi x0,  x0, 50
    add  x4,  x3, x0          # (3) x0 on rs2                                    -> 7
    mul  x0,  x3, x3
    add  x5,  x0, x3          # (4) M-unit result written to x0 (49)             -> 7
    lh   x0,  0(x12)
    add  x6,  x0, x0          # (5) load result (77) written to x0               -> 0
    addi x7,  x0, 5
    csrrw x0, 0x340, x7       # (6) CSR write with rd = x0 ...
    csrrw x0, 0x340, x7       #     ... second write returns old value 5 to x0
    add  x8,  x0, x7          #                                                  -> 5
    addi x0,  x0, 1
    addi x9,  x0, 2
    addi x10, x0, 3
    add  x10, x0, x0          # (7) register-file read of x0 after several writes -> 0
    # Check 1: MEM, rd=x0 not forwarded
    li   x11, 0x0000
    bne  x1, x11, fail_1
    # Check 2: WB, rd=x0 not forwarded
    li   x11, 0x0000
    bne  x2, x11, fail_2
    # Check 3: x0 as rs2 == 7
    li   x11, 0x0007
    bne  x4, x11, fail_3
    # Check 4: MUL to x0 not forwarded
    li   x11, 0x0007
    bne  x5, x11, fail_4
    # Check 5: load to x0 not forwarded
    li   x11, 0x0000
    bne  x6, x11, fail_5
    # Check 6: CSR read to x0 not forwarded
    li   x11, 0x0005
    bne  x8, x11, fail_6
    # Check 7: x0 reads zero from the register file
    li   x11, 0x0000
    bne  x10, x11, fail_7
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
