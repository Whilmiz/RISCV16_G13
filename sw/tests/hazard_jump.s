.text
# G13 / T13 -- hazard_jump.s : JAL/JALR link register used immediately; JALR base from the previous instruction or a load
# Registers: x15 = TOHOST_ADDR, x14 = result code, x11 = check temp.
# Self-checking: stores 0x600D to TOHOST on success, 0xBAD0 + n on the first failing check n.
start:
    bne  x13, x0, fail_11      # a stray jump back to 'start' would find x13 already set
    addi x13, x0, 1
    li   x15, 0x80FE
    jal  x1,  after_jal
link_slot:
    jal  x0,  fail_1           # skipped by the first JAL
after_jal:
    addi x2,  x1, 0            # link consumed by the first instruction at the target
    la   x3,  link_slot
    bne  x2,  x3, fail_2
    la   x6,  jalr_target      # lui+addi: the addi writes x6 right before the JALR
    jalr x5,  0(x6)            # JALR base from the previous instruction
after_jalr:
    jal  x0,  fail_3           # skipped by the JALR
jalr_target:
    addi x8,  x5, 0            # JALR link consumed immediately
    la   x7,  after_jalr
    bne  x8,  x7, fail_4
    # jump to the very next instruction: when the front end predicts the jump nothing is flushed
    # and the link is consumed one cycle after it is produced (MEM -> EX forwarding)
    jal  x1,  jn1
jn1:
    addi x9,  x1, 0
    la   x3,  jn1
    bne  x9,  x3, fail_5
    la   x6,  jn2
    jalr x5,  0(x6)
jn2:
    addi x10, x5, 0
    la   x7,  jn2
    bne  x10, x7, fail_6
    # JALR whose base register is a load result (load-use bubble on the base)
    li   x12, 0x0100
    la   x4,  jl_target
    sh   x4,  0(x12)
    lh   x6,  0(x12)
    jalr x5,  0(x6)
jl_skip:
    jal  x0,  fail_7
jl_target:
    addi x8,  x5, 0
    la   x7,  jl_skip
    bne  x8,  x7, fail_8
    # JALR with a non-zero offset, base from the previous instruction
    la   x6,  jo_base
    jalr x5,  4(x6)
jo_base:
    jal  x0,  fail_9           # skipped: the JALR goes to jo_base + 4
    addi x8,  x5, 0            # jump target, link consumed immediately
    la   x7,  jo_base
    bne  x8,  x7, fail_10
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
