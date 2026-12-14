"""Writes random test programs to programs/r*_random.s.

The programs use only x1..x7 for results, so almost every instruction
depends on one of the few before it: that is what exercises forwarding,
load-use stalls and store-data forwarding. Branches and jumps only go
forward, so every program ends. Loads and stores stay inside a 256-byte
window based at x8, which is set once and never changed.

The seed is fixed, so the same files come out every time.
Run: python tools/gen_random.py [count] [length]
"""
import os
import random
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

R_OPS = ["add", "sub", "sll", "slt", "sltu", "xor", "srl", "sra", "or", "and"]
I_OPS = ["addi", "slti", "sltiu", "xori", "ori", "andi"]
SH_OPS = ["slli", "srli", "srai"]
LOADS = [("lb", 1), ("lh", 2), ("lw", 4), ("lbu", 1), ("lhu", 2)]
STORES = [("sb", 1), ("sh", 2), ("sw", 4)]
BRANCHES = ["beq", "bne", "blt", "bge", "bltu", "bgeu"]


def reg(rng, allow_zero=True):
    lo = 0 if allow_zero and rng.random() < 0.08 else 1
    return f"x{rng.randint(lo, 7)}"


def program(rng, length):
    lines = ["# Random program from tools/gen_random.py. Do not edit by hand.",
             "        li   x8, 0x100"]
    for r in range(1, 8):
        lines.append(f"        li   x{r}, {rng.choice([0, 1, -1, 0x7FFFFFFF, -0x80000000, rng.randint(-5000, 5000), rng.getrandbits(32)])}")
    label = 0
    pending = []          # (label name, instructions left until it is placed)
    for _ in range(length):
        # place any labels whose distance has run out
        for item in list(pending):
            item[1] -= 1
            if item[1] <= 0:
                lines.append(f"{item[0]}:")
                pending.remove(item)
        k = rng.random()
        if k < 0.30:
            lines.append(f"        {rng.choice(R_OPS):5s} {reg(rng)}, {reg(rng)}, {reg(rng)}")
        elif k < 0.48:
            lines.append(f"        {rng.choice(I_OPS):5s} {reg(rng)}, {reg(rng)}, {rng.randint(-2048, 2047)}")
        elif k < 0.55:
            lines.append(f"        {rng.choice(SH_OPS):5s} {reg(rng)}, {reg(rng)}, {rng.randint(0, 31)}")
        elif k < 0.58:
            lines.append(f"        {rng.choice(['lui', 'auipc']):5s} {reg(rng)}, {rng.randint(0, 0xFFFFF)}")
        elif k < 0.72:
            op, size = rng.choice(LOADS)
            off = rng.randrange(0, 256, size)
            lines.append(f"        {op:5s} {reg(rng)}, {off}(x8)")
        elif k < 0.84:
            op, size = rng.choice(STORES)
            off = rng.randrange(0, 256, size)
            lines.append(f"        {op:5s} {reg(rng)}, {off}(x8)")
        elif k < 0.95:
            name = f"L{label}"
            label += 1
            lines.append(f"        {rng.choice(BRANCHES):5s} {reg(rng)}, {reg(rng)}, {name}")
            pending.append([name, rng.randint(1, 4)])
        elif k < 0.98:
            name = f"L{label}"
            label += 1
            lines.append(f"        jal   {reg(rng)}, {name}")
            pending.append([name, rng.randint(1, 3)])
        else:
            # computed jump: auipc + jalr over the next 1..3 instructions
            skip = rng.randint(1, 3)
            lines.append("        auipc x9, 0")
            lines.append(f"        jalr  {reg(rng)}, {8 + 4 * skip}(x9)")
            for _ in range(skip):
                lines.append(f"        addi  {reg(rng, False)}, x0, {rng.randint(1, 99)}   # skipped")
    for name, _ in pending:
        lines.append(f"{name}:")
    lines.append("        halt")
    return "\n".join(lines) + "\n"


def main():
    count = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    length = int(sys.argv[2]) if len(sys.argv) > 2 else 150
    rng = random.Random(20261215)
    for n in range(1, count + 1):
        path = os.path.join(ROOT, "programs", f"r{n:02d}_random.s")
        with open(path, "w", newline="\n") as f:
            f.write(program(rng, length))
    print(f"wrote {count} random programs of {length} instructions")


if __name__ == "__main__":
    main()
