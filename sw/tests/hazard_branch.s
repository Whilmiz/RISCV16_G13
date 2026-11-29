.text
# G13 / T13 -- hazard_branch.s : branch operands from the previous ALU instruction and from a load; taken and not taken
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    bne  x13, x0, fail_11      # a stray jump back to 'start' would find x13 already set
    addi x13, x0, 1
    li   x15, 0x80FE
    li   x12, 0x0100
    addi x1,  x0, 10
    sh   x1,  0(x12)
    addi x2,  x0, 10
    beq  x1,  x2, b1           # rs2 from MEM, taken
    jal  x0,  fail_1
b1:
    lh   x3,  0(x12)
    beq  x3,  x1, b2           # rs1 is a load result (load-use bubble), taken
    jal  x0,  fail_2
b2:
    lh   x4,  0(x12)
    beq  x1,  x4, b3           # rs2 is a load result, taken
    jal  x0,  fail_3
b3:
    addi x5,  x0, 0
    bne  x5,  x1, b4           # rs1 from MEM, taken
    jal  x0,  fail_4
b4:
    addi x6,  x0, -1
    addi x7,  x0, 1
    blt  x6,  x7, b5           # signed -1 < 1, rs1 from WB, rs2 from MEM: taken
    jal  x0,  fail_5
b5:
    addi x6,  x0, -1
    addi x7,  x0, 1
    bltu x7,  x6, b6           # unsigned 1 < 0xFFFF: taken
    jal  x0,  fail_6
b6:
    addi x8,  x0, 3
    addi x9,  x0, 3
    bne  x8,  x9, fail_7       # not taken (equal, forwarded)
    addi x8,  x0, 5
    addi x9,  x0, 6
    beq  x8,  x9, fail_8       # not taken
    addi x8,  x0, -2
    addi x9,  x0, 2
    bltu x8,  x9, fail_9       # not taken: 0xFFFE is not below 2 unsigned
    addi x5,  x0, 1
    # Check 10: fall-through code after the last branch ran: x5 == 1
    li   x11, 0x0001
    bne  x5, x11, fail_10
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
