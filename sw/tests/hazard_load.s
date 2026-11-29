.text
# G13 / T13 -- hazard_load.s : load-use on rs1, on rs2 and on both; independent instruction after a load (no stall)
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    li   x12, 0x0100
    li   x1,  0x0123
    sh   x1,  0(x12)
    li   x2,  0x0456
    sh   x2,  2(x12)
    lh   x3,  0(x12)
    add  x4,  x3, x3          # load-use on both operands             -> 0x0246
    lh   x5,  2(x12)
    add  x6,  x0, x5          # load-use on rs2 only                  -> 0x0456
    lh   x7,  0(x12)
    add  x8,  x7, x0          # load-use on rs1 only                  -> 0x0123
    lh   x9,  2(x12)
    addi x10, x0, 4           # independent instruction: no stall
    add  x13, x9, x10         # load result arrives from WB (d2)      -> 0x045A
    lh   x3,  0(x12)
    addi x10, x0, 1
    addi x9,  x0, 1
    add  x5,  x3, x3          # load result via register file (d3)    -> 0x0246
    lh   x7,  2(x12)
    sub  x2,  x7, x1          # load on rs1, ALU result on rs2 side   -> 0x0333
    # Check 1: load-use both == 0x0246
    li   x11, 0x0246
    bne  x4, x11, fail_1
    # Check 2: load-use rs2 == 0x0456
    li   x11, 0x0456
    bne  x6, x11, fail_2
    # Check 3: load-use rs1 == 0x0123
    li   x11, 0x0123
    bne  x8, x11, fail_3
    # Check 4: load, independent, use == 0x045A
    li   x11, 0x045A
    bne  x13, x11, fail_4
    # Check 5: load at distance 3 == 0x0246
    li   x11, 0x0246
    bne  x5, x11, fail_5
    # Check 6: load rs1 minus x1 == 0x0333
    li   x11, 0x0333
    bne  x2, x11, fail_6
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
