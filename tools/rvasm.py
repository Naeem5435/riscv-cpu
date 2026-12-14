"""Small RV32I assembler for the test programs.

Supports every RV32I base instruction the cores implement, labels, comments
(# or //) and these pseudo-instructions:
  nop, li, mv, not, neg, j, jr, ret, call (jal ra), beqz, bnez, bltz, bgez,
  bgtz, blez, bgt, ble, bgtu, bleu, seqz, snez, halt (jal x0, 0)

Usage: python rvasm.py prog.s  -> prints one hex word per line
"""
import re
import sys

REG_ALIASES = {
    "zero": 0, "ra": 1, "sp": 2, "gp": 3, "tp": 4, "t0": 5, "t1": 6, "t2": 7,
    "s0": 8, "fp": 8, "s1": 9, "a0": 10, "a1": 11, "a2": 12, "a3": 13, "a4": 14,
    "a5": 15, "a6": 16, "a7": 17, "s2": 18, "s3": 19, "s4": 20, "s5": 21,
    "s6": 22, "s7": 23, "s8": 24, "s9": 25, "s10": 26, "s11": 27, "t3": 28,
    "t4": 29, "t5": 30, "t6": 31,
}

R_TYPE = {  # name: (funct7, funct3)
    "add": (0x00, 0), "sub": (0x20, 0), "sll": (0x00, 1), "slt": (0x00, 2),
    "sltu": (0x00, 3), "xor": (0x00, 4), "srl": (0x00, 5), "sra": (0x20, 5),
    "or": (0x00, 6), "and": (0x00, 7),
}
I_ALU = {"addi": 0, "slti": 2, "sltiu": 3, "xori": 4, "ori": 6, "andi": 7}
I_SHIFT = {"slli": (0x00, 1), "srli": (0x00, 5), "srai": (0x20, 5)}
LOADS = {"lb": 0, "lh": 1, "lw": 2, "lbu": 4, "lhu": 5}
STORES = {"sb": 0, "sh": 1, "sw": 2}
BRANCHES = {"beq": 0, "bne": 1, "blt": 4, "bge": 5, "bltu": 6, "bgeu": 7}

OP_LUI, OP_AUIPC, OP_JAL, OP_JALR = 0x37, 0x17, 0x6F, 0x67
OP_BRANCH, OP_LOAD, OP_STORE, OP_IMM, OP_REG = 0x63, 0x03, 0x23, 0x13, 0x33


class AsmError(Exception):
    pass


def reg(tok):
    t = tok.strip().lower()
    if t in REG_ALIASES:
        return REG_ALIASES[t]
    m = re.fullmatch(r"x(\d+)", t)
    if m and int(m.group(1)) < 32:
        return int(m.group(1))
    raise AsmError(f"bad register '{tok}'")


def num(tok):
    t = tok.strip().lower()
    try:
        return int(t, 0)
    except ValueError:
        raise AsmError(f"bad number '{tok}'")


def check_range(v, lo, hi, what):
    if not lo <= v <= hi:
        raise AsmError(f"{what} {v} out of range [{lo}, {hi}]")


# ---------------- encoders ----------------
def enc_r(f7, rs2, rs1, f3, rd, op):
    return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op


def enc_i(imm, rs1, f3, rd, op):
    check_range(imm, -2048, 2047, "I-immediate")
    return ((imm & 0xFFF) << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op


def enc_s(imm, rs2, rs1, f3, op):
    check_range(imm, -2048, 2047, "S-immediate")
    imm &= 0xFFF
    return ((imm >> 5) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | ((imm & 0x1F) << 7) | op


def enc_b(off, rs2, rs1, f3, op):
    check_range(off, -4096, 4094, "branch offset")
    if off & 1:
        raise AsmError("branch offset must be even")
    o = off & 0x1FFF
    return (((o >> 12) & 1) << 31) | (((o >> 5) & 0x3F) << 25) | (rs2 << 20) | (rs1 << 15) | \
           (f3 << 12) | (((o >> 1) & 0xF) << 8) | (((o >> 11) & 1) << 7) | op


def enc_u(imm, rd, op):
    check_range(imm, -(1 << 19), (1 << 20) - 1, "U-immediate")
    return ((imm & 0xFFFFF) << 12) | (rd << 7) | op


def enc_j(off, rd, op):
    check_range(off, -(1 << 20), (1 << 20) - 2, "jump offset")
    if off & 1:
        raise AsmError("jump offset must be even")
    o = off & 0x1FFFFF
    return (((o >> 20) & 1) << 31) | (((o >> 1) & 0x3FF) << 21) | (((o >> 11) & 1) << 20) | \
           (((o >> 12) & 0xFF) << 12) | (rd << 7) | op


def split_li(value):
    """Split a 32-bit constant into (upper20, lower12) for lui + addi."""
    value &= 0xFFFFFFFF
    lo = value & 0xFFF
    if lo >= 0x800:
        lo -= 0x1000
    hi = ((value - lo) >> 12) & 0xFFFFF
    return hi, lo


# ---------------- parsing ----------------
def tokenize(line):
    line = line.split("#")[0].split("//")[0].strip()
    if not line:
        return None, []
    parts = line.split(None, 1)
    mnem = parts[0].lower()
    ops = []
    if len(parts) > 1:
        ops = [o.strip() for o in parts[1].split(",") if o.strip()]
    return mnem, ops


def mem_operand(tok):
    m = re.fullmatch(r"\s*(-?\w*)\s*\(\s*(\w+)\s*\)\s*", tok)
    if not m:
        raise AsmError(f"bad memory operand '{tok}', expected offset(reg)")
    off = num(m.group(1)) if m.group(1) else 0
    return off, reg(m.group(2))


def expand(mnem, ops):
    """Expand pseudo-instructions. Returns a list of (mnem, ops)."""
    def need(n):
        if len(ops) != n:
            raise AsmError(f"'{mnem}' needs {n} operands, got {len(ops)}")

    if mnem == "nop":
        need(0); return [("addi", ["x0", "x0", "0"])]
    if mnem == "halt":
        need(0); return [("jal", ["x0", "0"])]
    if mnem == "li":
        need(2)
        v = num(ops[1])
        check_range(v, -(1 << 31), (1 << 32) - 1, "li value")
        if -2048 <= v <= 2047:
            return [("addi", [ops[0], "x0", str(v)])]
        hi, lo = split_li(v)
        out = [("lui", [ops[0], str(hi)])]
        if lo != 0:
            out.append(("addi", [ops[0], ops[0], str(lo)]))
        return out
    if mnem == "mv":
        need(2); return [("addi", [ops[0], ops[1], "0"])]
    if mnem == "not":
        need(2); return [("xori", [ops[0], ops[1], "-1"])]
    if mnem == "neg":
        need(2); return [("sub", [ops[0], "x0", ops[1]])]
    if mnem == "seqz":
        need(2); return [("sltiu", [ops[0], ops[1], "1"])]
    if mnem == "snez":
        need(2); return [("sltu", [ops[0], "x0", ops[1]])]
    if mnem == "j":
        need(1); return [("jal", ["x0", ops[0]])]
    if mnem == "call":
        need(1); return [("jal", ["ra", ops[0]])]
    if mnem == "jal" and len(ops) == 1:
        return [("jal", ["ra", ops[0]])]
    if mnem == "jr":
        need(1); return [("jalr", ["x0", f"0({ops[0]})"])]
    if mnem == "ret":
        need(0); return [("jalr", ["x0", "0(ra)"])]
    if mnem == "beqz":
        need(2); return [("beq", [ops[0], "x0", ops[1]])]
    if mnem == "bnez":
        need(2); return [("bne", [ops[0], "x0", ops[1]])]
    if mnem == "bltz":
        need(2); return [("blt", [ops[0], "x0", ops[1]])]
    if mnem == "bgez":
        need(2); return [("bge", [ops[0], "x0", ops[1]])]
    if mnem == "bgtz":
        need(2); return [("blt", ["x0", ops[0], ops[1]])]
    if mnem == "blez":
        need(2); return [("bge", ["x0", ops[0], ops[1]])]
    if mnem in ("bgt", "ble", "bgtu", "bleu"):
        need(3)
        real = {"bgt": "blt", "ble": "bge", "bgtu": "bltu", "bleu": "bgeu"}[mnem]
        return [(real, [ops[1], ops[0], ops[2]])]
    return [(mnem, ops)]


def target(tok, labels, pc):
    t = tok.strip()
    if t in labels:
        return labels[t] - pc
    return num(t)        # a plain number is a byte offset from this instruction


def encode(mnem, ops, labels, pc):
    def need(n):
        if len(ops) != n:
            raise AsmError(f"'{mnem}' needs {n} operands, got {len(ops)}")

    if mnem in R_TYPE:
        need(3)
        f7, f3 = R_TYPE[mnem]
        return enc_r(f7, reg(ops[2]), reg(ops[1]), f3, reg(ops[0]), OP_REG)
    if mnem in I_ALU:
        need(3)
        return enc_i(num(ops[2]), reg(ops[1]), I_ALU[mnem], reg(ops[0]), OP_IMM)
    if mnem in I_SHIFT:
        need(3)
        f7, f3 = I_SHIFT[mnem]
        sh = num(ops[2])
        check_range(sh, 0, 31, "shift amount")
        return enc_r(f7, sh, reg(ops[1]), f3, reg(ops[0]), OP_IMM)
    if mnem in LOADS:
        need(2)
        off, base = mem_operand(ops[1])
        return enc_i(off, base, LOADS[mnem], reg(ops[0]), OP_LOAD)
    if mnem in STORES:
        need(2)
        off, base = mem_operand(ops[1])
        return enc_s(off, reg(ops[0]), base, STORES[mnem], OP_STORE)
    if mnem in BRANCHES:
        need(3)
        return enc_b(target(ops[2], labels, pc), reg(ops[1]), reg(ops[0]), BRANCHES[mnem], OP_BRANCH)
    if mnem == "jal":
        need(2)
        return enc_j(target(ops[1], labels, pc), reg(ops[0]), OP_JAL)
    if mnem == "jalr":
        if len(ops) == 2:
            off, base = mem_operand(ops[1])
        elif len(ops) == 3:
            base, off = reg(ops[1]), num(ops[2])
        else:
            raise AsmError("jalr needs 'rd, off(rs1)' or 'rd, rs1, off'")
        return enc_i(off, base, 0, reg(ops[0]), OP_JALR)
    if mnem == "lui":
        need(2)
        return enc_u(num(ops[1]), reg(ops[0]), OP_LUI)
    if mnem == "auipc":
        need(2)
        return enc_u(num(ops[1]), reg(ops[0]), OP_AUIPC)
    raise AsmError(f"unknown instruction '{mnem}'")


def assemble(text):
    """Assemble source text. Returns a list of 32-bit words."""
    # pass 1: expand pseudo-instructions and find label addresses
    items, labels, pc = [], {}, 0
    for lineno, raw in enumerate(text.splitlines(), 1):
        line = raw.split("#")[0].split("//")[0]
        while True:
            m = re.match(r"\s*([A-Za-z_.][\w.]*)\s*:(.*)", line)
            if not m:
                break
            name = m.group(1)
            if name in labels:
                raise AsmError(f"line {lineno}: label '{name}' defined twice")
            labels[name] = pc
            line = m.group(2)
        try:
            mnem, ops = tokenize(line)
            if mnem is None:
                continue
            for e in expand(mnem, ops):
                items.append((lineno, raw.strip(), e[0], e[1], pc))
                pc += 4
        except AsmError as err:
            raise AsmError(f"line {lineno}: {err}  ->  {raw.strip()}")
    # pass 2: encode
    words = []
    for lineno, raw, mnem, ops, ipc in items:
        try:
            words.append(encode(mnem, ops, labels, ipc) & 0xFFFFFFFF)
        except AsmError as err:
            raise AsmError(f"line {lineno}: {err}  ->  {raw}")
    return words


if __name__ == "__main__":
    src = open(sys.argv[1], encoding="utf-8").read()
    for w in assemble(src):
        print(f"{w:08x}")
