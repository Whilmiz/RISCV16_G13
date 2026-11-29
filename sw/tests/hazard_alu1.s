.text
# G13 / T13 -- hazard_alu1.s : distance-1 (MEM->EX) forwarding on rs1, on rs2 and on both
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    addi x9,  x0, 100         # far operands: read from the register file below
    addi x10, x0, 3
    addi x8,  x0, 1           # spacer: x9 is now 3+ instructions old
    addi x1,  x0, 5
    add  x2,  x1, x9          # A: rs1 from MEM, rs2 from RF            -> 105
    addi x3,  x0, 6
    add  x4,  x9, x3          # B: rs1 from RF,  rs2 from MEM           -> 106
    addi x5,  x0, 4
    add  x6,  x5, x5          # C: both operands from MEM (same reg)    -> 8
    addi x7,  x0, 2
    addi x1,  x0, 10
    sub  x8,  x1, x7          # D: rs1 from MEM (x1), rs2 from WB (x7)  -> 8
    addi x7,  x0, 3
    addi x1,  x0, 20
    sub  x5,  x7, x1          # E: rs1 from WB (x7), rs2 from MEM (x1)  -> -17
    addi x1,  x0, 1
    add  x1,  x1, x1          # F: dependent chain on one register: 2, 4, 8, 16
    add  x1,  x1, x1
    add  x1,  x1, x1
    add  x1,  x1, x1
    # Check 1: A rs1 MEM / rs2 RF == 105
    li   x11, 0x0069
    bne  x2, x11, fail_1
    # Check 2: B rs1 RF / rs2 MEM == 106
    li   x11, 0x006A
    bne  x4, x11, fail_2
    # Check 3: C both MEM == 8
    li   x11, 0x0008
    bne  x6, x11, fail_3
    # Check 4: D rs1 MEM / rs2 WB == 8
    li   x11, 0x0008
    bne  x8, x11, fail_4
    # Check 5: E rs1 WB / rs2 MEM == -17
    li   x11, 0xFFEF
    bne  x5, x11, fail_5
    # Check 6: F chain == 16
    li   x11, 0x0010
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
