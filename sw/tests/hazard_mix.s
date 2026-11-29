.text
# T13-4 / hazard_mix.s: 200 generated instruction lines
# Deterministic seed 0x130013. Rebuild: python3 scripts/gen_hazard_mix.py
# Prepares RAM and registers, then executes the randomized hazard mix.
start:
    li x15, 0x80FE
    li x12, 0x0100
    sh x0, 0(x12)
    sh x0, 2(x12)
    sh x0, 4(x12)
    sh x0, 6(x12)
    sh x0, 8(x12)
    sh x0, 10(x12)
    sh x0, 12(x12)
    sh x0, 14(x12)
    sh x0, 16(x12)
    sh x0, 18(x12)
    sh x0, 20(x12)
    sh x0, 22(x12)
    sh x0, 24(x12)
    sh x0, 26(x12)
    sh x0, 28(x12)
    sh x0, 30(x12)
    # --- BEGIN EXACTLY 200 GENERATED INSTRUCTIONS ---
    and x4, x10, x1
    addi x8, x4, 29
    addi x3, x8, -22
    divu x7, x10, x2
    srai x3, x7, 12
    srai x3, x3, 13
    slli x3, x6, 7
    and x5, x7, x3
    xori x4, x6, 15
    ori x2, x4, -5
    sltu x8, x8, x0
    divu x3, x8, x0
    srai x2, x3, 10
    and x1, x2, x3
    sltu x2, x1, x1
    add x10, x1, x2
    divu x9, x10, x3
    slli x5, x2, 1
    srai x7, x0, 10
    sub x3, x7, x5
    srai x4, x3, 4
    add x10, x4, x4
    or x10, x10, x10
    xori x9, x10, 18
    remu x1, x9, x9
    andi x4, x1, -21
    sh x4, 10(x12)
    add x5, x8, x4
    mul x6, x5, x3
    mul x5, x7, x3
    beq x0, x0, mix_branch_30
    addi x10, x10, 1
mix_branch_30:
    addi x5, x7, -20
    sh x5, 8(x12)
    and x9, x4, x5
    sub x7, x9, x1
    srli x4, x7, 12
    ori x3, x4, 7
    srli x9, x3, 8
    xor x1, x10, x4
    srli x8, x1, 13
    sub x8, x8, x2
    divu x1, x6, x4
    and x9, x1, x1
    sltu x9, x8, x9
    or x1, x9, x9
    xor x4, x1, x8
    slli x7, x0, 14
    addi x4, x7, 29
    xor x8, x1, x4
    slt x3, x8, x0
    sub x9, x3, x3
    xor x4, x9, x0
    add x3, x4, x4
    xor x4, x5, x3
    sub x7, x3, x8
    addi x2, x3, -6
    lh x7, 12(x12)
    sub x8, x7, x7
    sltu x1, x3, x0
    divu x9, x1, x4
    sltu x7, x9, x9
    sltu x9, x7, x0
    lh x9, 4(x12)
    andi x3, x9, -27
    mul x4, x3, x3
    srli x3, x4, 4
    ori x1, x8, -56
    sltu x4, x10, x1
    sltu x4, x4, x2
    bne x0, x0, mix_branch_70
    addi x10, x10, 1
mix_branch_70:
    xori x2, x4, -8
    and x3, x9, x2
    xori x10, x3, 50
    srai x9, x10, 1
    andi x6, x9, 37
    slli x4, x9, 0
    andi x6, x8, -37
    slli x1, x6, 4
    xor x7, x8, x1
    xori x3, x7, -32
    sltu x6, x3, x3
    sltu x9, x4, x6
    andi x7, x10, -59
    slli x8, x7, 6
    sh x0, 18(x12)
    xori x4, x2, -8
    slli x4, x6, 0
    mul x8, x2, x4
    mul x6, x8, x8
    addi x2, x3, 15
    or x5, x2, x2
    xori x5, x5, 49
    ori x5, x5, -20
    divu x5, x0, x3
    mul x10, x5, x10
    xor x7, x10, x10
    sub x1, x7, x7
    mul x8, x7, x2
    sh x8, 2(x12)
    slt x8, x8, x2
    addi x6, x8, -23
    ori x1, x6, 12
    xori x9, x1, 58
    srai x3, x4, 6
    xor x6, x3, x3
    slli x3, x6, 6
    divu x7, x2, x3
    slli x10, x10, 14
    jal x0, mix_branch_110
    addi x10, x10, 1
mix_branch_110:
    srli x10, x10, 5
    divu x5, x10, x3
    add x7, x0, x5
    xor x5, x7, x7
    xor x8, x5, x9
    sltu x9, x8, x8
    sh x9, 28(x12)
    srli x6, x9, 10
    mul x6, x8, x7
    or x10, x9, x6
    sh x1, 4(x12)
    lh x4, 24(x12)
    andi x1, x4, 45
    lh x8, 14(x12)
    andi x4, x7, 10
    srli x4, x4, 0
    divu x5, x4, x4
    ori x3, x1, 60
    srli x10, x3, 0
    or x1, x9, x9
    sh x1, 16(x12)
    addi x2, x8, 6
    remu x10, x2, x3
    sh x0, 0(x12)
    sh x3, 16(x12)
    ori x9, x3, 25
    xori x1, x9, -25
    add x7, x6, x10
    slli x7, x7, 1
    sub x7, x9, x10
    divu x2, x5, x1
    addi x3, x5, 48
    srai x7, x3, 5
    ori x9, x7, -23
    xor x4, x7, x1
    sh x9, 18(x12)
    or x4, x9, x5
    xori x9, x7, 2
    bne x0, x0, mix_branch_150
    addi x10, x10, 1
mix_branch_150:
    ori x3, x2, 13
    remu x8, x1, x0
    and x5, x8, x8
    divu x7, x0, x0
    or x6, x9, x7
    sh x6, 16(x12)
    sub x8, x6, x6
    sh x8, 0(x12)
    xori x6, x8, -23
    sub x10, x10, x1
    sub x7, x2, x8
    slli x6, x10, 9
    sh x6, 20(x12)
    sltu x2, x6, x6
    addi x1, x2, -1
    srli x3, x1, 4
    sltu x5, x3, x3
    xor x8, x5, x0
    slli x9, x6, 15
    sltu x1, x7, x9
    and x9, x7, x2
    slt x5, x9, x9
    lh x2, 28(x12)
    xor x10, x8, x0
    ori x8, x10, -29
    slt x5, x2, x8
    sltu x3, x5, x5
    slt x2, x7, x3
    or x5, x4, x2
    and x4, x9, x5
    sh x1, 6(x12)
    srli x9, x1, 5
    ori x9, x9, -59
    mul x5, x3, x9
    addi x2, x5, -37
    srai x9, x4, 6
    sltu x9, x5, x4
    srli x4, x9, 6
    beq x0, x0, mix_branch_190
    addi x10, x10, 1
mix_branch_190:
    andi x9, x4, -34
    add x9, x9, x8
    mul x7, x7, x8
    sh x4, 26(x12)
    srai x10, x10, 11
    andi x5, x10, -45
    remu x3, x5, x5
    add x3, x3, x3
    # --- END 200 GENERATED INSTRUCTIONS ---
    # Check 1: final x1 == 0x0000
    li x11, 0x0000
    bne x1, x11, fail_1
    # Check 2: final x2 == 0xFFDB
    li x11, 0xFFDB
    bne x2, x11, fail_2
    # Check 3: final x3 == 0x0000
    li x11, 0x0000
    bne x3, x11, fail_3
    # Check 4: final x4 == 0x0000
    li x11, 0x0000
    bne x4, x11, fail_4
    # Check 5: final x5 == 0x0000
    li x11, 0x0000
    bne x5, x11, fail_5
    # Check 6: final x6 == 0x5A00
    li x11, 0x5A00
    bne x6, x11, fail_6
    # Check 7: final x7 == 0x0000
    li x11, 0x0000
    bne x7, x11, fail_7
    # Check 8: final x8 == 0xFFE3
    li x11, 0xFFE3
    bne x8, x11, fail_8
    # Check 9: final x9 == 0xFFE3
    li x11, 0xFFE3
    bne x9, x11, fail_9
    # Check 10: final x10 == 0x0000
    li x11, 0x0000
    bne x10, x11, fail_10
    # Check 11: final RAM[0] == 0x0000
    lh x10, 0(x12)
    li x11, 0x0000
    bne x10, x11, fail_11
    # Check 12: final RAM[3] == 0x0000
    lh x10, 6(x12)
    li x11, 0x0000
    bne x10, x11, fail_12
    # Check 13: final RAM[7] == 0x0000
    lh x10, 14(x12)
    li x11, 0x0000
    bne x10, x11, fail_13
    # Check 14: final RAM[15] == 0x0000
    lh x10, 30(x12)
    li x11, 0x0000
    bne x10, x11, fail_14
pass:
    li x14, 0x600D
    sh x14, 0(x15)
stop:
    jal x0, stop
fail_1:
    li x14, 0xBAD1
    sh x14, 0(x15)
    jal x0, stop
fail_2:
    li x14, 0xBAD2
    sh x14, 0(x15)
    jal x0, stop
fail_3:
    li x14, 0xBAD3
    sh x14, 0(x15)
    jal x0, stop
fail_4:
    li x14, 0xBAD4
    sh x14, 0(x15)
    jal x0, stop
fail_5:
    li x14, 0xBAD5
    sh x14, 0(x15)
    jal x0, stop
fail_6:
    li x14, 0xBAD6
    sh x14, 0(x15)
    jal x0, stop
fail_7:
    li x14, 0xBAD7
    sh x14, 0(x15)
    jal x0, stop
fail_8:
    li x14, 0xBAD8
    sh x14, 0(x15)
    jal x0, stop
fail_9:
    li x14, 0xBAD9
    sh x14, 0(x15)
    jal x0, stop
fail_10:
    li x14, 0xBADA
    sh x14, 0(x15)
    jal x0, stop
fail_11:
    li x14, 0xBADB
    sh x14, 0(x15)
    jal x0, stop
fail_12:
    li x14, 0xBADC
    sh x14, 0(x15)
    jal x0, stop
fail_13:
    li x14, 0xBADD
    sh x14, 0(x15)
    jal x0, stop
fail_14:
    li x14, 0xBADE
    sh x14, 0(x15)
    jal x0, stop
