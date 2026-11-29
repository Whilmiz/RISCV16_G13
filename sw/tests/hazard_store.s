.text
# G13 / T13 -- hazard_store.s : store data and store address taken from the previous instruction or from a load
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    li   x15, 0x80FE
    li   x12, 0x0100
    addi x4,  x0, 55
    sh   x4,  0(x12)          # data from the preceding ADDI
    addi x3,  x12, 2
    sh   x4,  0(x3)           # address from the preceding ADDI
    lh   x5,  0(x12)
    sh   x5,  4(x12)          # data from the preceding load (load-use)
    lh   x6,  2(x12)
    addi x7,  x6, 1
    sh   x7,  6(x12)          # data from an ALU op that depends on a load
    li   x6,  0x0120
    sh   x6,  8(x12)          # pointer table entry
    lh   x10, 8(x12)
    sh   x4,  0(x10)          # address from the preceding load (load-use on the base)
    addi x9,  x12, 10
    addi x13, x0, 564
    sh   x13, 0(x9)           # data from d1 (MEM), address from d2 (WB)
    lh   x1,  0(x12)
    lh   x2,  2(x12)
    lh   x8,  4(x12)
    lh   x9,  6(x12)
    lh   x5,  0(x10)
    lh   x6,  10(x12)
    # Check 1: ADDI -> store data == 0x37
    li   x11, 0x0037
    bne  x1, x11, fail_1
    # Check 2: ADDI -> store address == 0x37
    li   x11, 0x0037
    bne  x2, x11, fail_2
    # Check 3: load -> store data == 0x37
    li   x11, 0x0037
    bne  x8, x11, fail_3
    # Check 4: load, ALU -> store data == 0x38
    li   x11, 0x0038
    bne  x9, x11, fail_4
    # Check 5: load -> store address == 0x37
    li   x11, 0x0037
    bne  x5, x11, fail_5
    # Check 6: MEM data + WB address == 0x234
    li   x11, 0x0234
    bne  x6, x11, fail_6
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
