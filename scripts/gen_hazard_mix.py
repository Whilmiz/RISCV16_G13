#!/usr/bin/env python3
"""G13/T13 deterministic 200-instruction RV16I+M hazard mix generator.

Rebuild with: python3 scripts/gen_hazard_mix.py
Only produces sw/tests/hazard_mix.s; does not modify the coordinator header.
The random sequence has EXACTLY 200 instruction lines (excludes setup/checks).
"""
from pathlib import Path
import random

HERE=Path(__file__).resolve().parent
OUT=HERE.parent/'sw'/'tests'/'hazard_mix.s'
SEED=0x130013
RNG=random.Random(SEED)
MASK=0xffff
state=[0]*16
ram=[0]*16
OPS=['add','sub','xor','or','and','addi','xori','ori','andi',
     'slli','srli','srai','mul','divu','remu','lh','sh','slt','sltu']
lines=[]
previous_rd=1

def sx16(v):
    v &= MASK
    return v-65536 if v>=32768 else v

def source():
    return previous_rd if RNG.random()<0.48 else RNG.randrange(0,11)

def append(line):
    lines.append('    '+line)

while len([x for x in lines if x.startswith('    ')]) < 200:
    count=sum(x.startswith('    ') for x in lines)
    if count in (30,70,110,150,190):
        tag=f'mix_branch_{count}'
        if count==70 or count==150:
            append(f'bne x0, x0, {tag}') # not taken
            append('addi x10, x10, 1') # executes
            state[10]=(state[10]+1)&MASK
        elif count==110:
            append(f'jal x0, {tag}') # taken, skip next instruction
            append('addi x10, x10, 1')
        else:
            append(f'beq x0, x0, {tag}') # taken, skip next instruction
            append('addi x10, x10, 1')
        lines.append(tag+':')
        continue
    op=RNG.choice(OPS)
    rd=RNG.randrange(1,11)
    a=source()
    b=source()
    if op in ('add','sub','xor','or','and','mul','divu','remu','slt','sltu'):
        append(f'{op} x{rd}, x{a}, x{b}')
        av,bv=state[a],state[b]
        if op=='add': v=av+bv
        elif op=='sub': v=av-bv
        elif op=='xor': v=av^bv
        elif op=='or': v=av|bv
        elif op=='and': v=av&bv
        elif op=='mul': v=av*bv
        elif op=='divu': v=0xffff if bv==0 else av//bv
        elif op=='remu': v=av if bv==0 else av%bv
        elif op=='slt': v=int(sx16(av)<sx16(bv))
        else: v=int(av<bv)
        state[rd]=v&MASK
    elif op in ('addi','xori','ori','andi'):
        imm=RNG.randrange(-60,61)
        append(f'{op} x{rd}, x{a}, {imm}')
        iv=imm&MASK
        if op=='addi': v=state[a]+imm
        elif op=='xori': v=state[a]^iv
        elif op=='ori': v=state[a]|iv
        else: v=state[a]&iv
        state[rd]=v&MASK
    elif op in ('slli','srli','srai'):
        sh=RNG.randrange(0,16)
        append(f'{op} x{rd}, x{a}, {sh}')
        if op=='slli': v=state[a]<<sh
        elif op=='srli': v=state[a]>>sh
        else: v=sx16(state[a])>>sh
        state[rd]=v&MASK
    elif op=='lh':
        slot=RNG.randrange(0,16)
        append(f'lh x{rd}, {slot*2}(x12)')
        state[rd]=ram[slot]
    else: # sh
        slot=RNG.randrange(0,16)
        append(f'sh x{a}, {slot*2}(x12)')
        ram[slot]=state[a]
        rd=a
    previous_rd=rd

n=sum(x.startswith('    ') for x in lines)
assert n==200,n
p=['.text', '# T13-4 / hazard_mix.s: 200 generated instruction lines',
   f'# Deterministic seed 0x{SEED:X}. Rebuild: python3 scripts/gen_hazard_mix.py',
   '# Prepares RAM and registers, then executes the randomized hazard mix.',
   'start:', '    li x15, 0x80FE', '    li x12, 0x0100']
for j in range(16):p.append(f'    sh x0, {j*2}(x12)')
p+=['    # --- BEGIN EXACTLY 200 GENERATED INSTRUCTIONS ---']+lines+['    # --- END 200 GENERATED INSTRUCTIONS ---']
for j in range(1,11):
    p.extend([f'    # Check {j}: final x{j} == 0x{state[j]:04X}',
              f'    li x11, 0x{state[j]:04X}',f'    bne x{j}, x11, fail_{j}'])
for j,slot in enumerate((0,3,7,15),start=11):
    p.extend([f'    # Check {j}: final RAM[{slot}] == 0x{ram[slot]:04X}',
              f'    lh x10, {slot*2}(x12)',f'    li x11, 0x{ram[slot]:04X}',f'    bne x10, x11, fail_{j}'])
p+=['pass:','    li x14, 0x600D','    sh x14, 0(x15)','stop:','    jal x0, stop']
for j in range(1,15):
    p.extend([f'fail_{j}:',f'    li x14, 0x{0xBAD0+j:04X}',
              '    sh x14, 0(x15)','    jal x0, stop'])
OUT.write_text('\n'.join(p)+'\n',encoding='utf-8')
print(f'Generated {OUT}: {n} randomized instructions; 14 self-checks; seed 0x{SEED:X}')

if __name__=='__main__':
    pass
