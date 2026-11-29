.text
# G13 / T13 -- hazard_freeze.s : data-RAM reads that miss the cache (bus wait) while an M instruction is in EX
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    li   x12, 0x0100
    addi x1,  x0, 7
    sh   x1,  0(x12)          # three different 8-byte cache lines (the cache has no write-allocate,
    sh   x1,  8(x12)          # so every first read below misses and the pipeline freezes)
    sh   x1,  16(x12)
    addi x2,  x0, 6           # producer: sits in the WB stage while the load below waits for the RAM
    lh   x3,  0(x12)          # miss 1: load stays in MEM, whole pipeline frozen
    mul  x4,  x2, x1          # M instruction in EX during the freeze; x2 must keep arriving from the held WB   -> 42
    add  x5,  x4, x3          #                                                                                  -> 49
    addi x9,  x5, 1           # producer                                                                         -> 50
    lh   x6,  8(x12)          # miss 2 (different line)
    mul  x7,  x9, x1          # x9 from the held WB register                                                     -> 350
    add  x8,  x7, x6          #                                                                                  -> 357
    addi x10, x0, 3           # producer
    lh   x13, 16(x12)         # miss 3
    add  x10, x10, x10        # ALU instruction in EX during the freeze, x10 from the held WB                    -> 6
    # Check 1: load after wait == 7
    li   x11, 0x0007
    bne  x3, x11, fail_1
    # Check 2: MUL, operand from held WB == 42
    li   x11, 0x002A
    bne  x4, x11, fail_2
    # Check 3: ADD == 49
    li   x11, 0x0031
    bne  x5, x11, fail_3
    # Check 4: second miss == 7
    li   x11, 0x0007
    bne  x6, x11, fail_4
    # Check 5: MUL, held WB operand == 350
    li   x11, 0x015E
    bne  x7, x11, fail_5
    # Check 6: ADD == 357
    li   x11, 0x0165
    bne  x8, x11, fail_6
    # Check 7: third miss == 7
    li   x11, 0x0007
    bne  x13, x11, fail_7
    # Check 8: ALU, held WB operand == 6
    li   x11, 0x0006
    bne  x10, x11, fail_8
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
