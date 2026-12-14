"""Reference model of RV32I, written straight from the ISA spec.

It runs a program the same way the hardware should and returns the final
registers and data memory, which the testbench then checks the cores against.

Memory layout matches the RTL: separate instruction and data memories of
1024 words each, both starting at address 0 (addresses wrap at 4 KB).
The program ends when it fetches `jal x0, 0` (halt).
"""

MASK = 0xFFFFFFFF
HALT = 0x0000006F
NOP = 0x00000013


def sext(value, bits):
    value &= (1 << bits) - 1
    return value - (1 << bits) if value >> (bits - 1) else value


def signed(v):
    return sext(v, 32)


class RV32I:
    def __init__(self, program, imem_words=1024, dmem_words=1024):
        self.imem = [NOP] * imem_words
        if len(program) > imem_words:
            raise ValueError("program too big")
        self.imem[:len(program)] = program
        self.dmem = [0] * dmem_words
        self.regs = [0] * 32
        self.pc = 0
        self.retired = 0

    # ---- memory helpers (aligned accesses only) ----
    def _idx(self, addr):
        return (addr >> 2) % len(self.dmem)

    def load(self, addr, f3):
        word = self.dmem[self._idx(addr)]
        off = addr & 3
        if f3 in (1, 5) and off & 1 or f3 == 2 and off:
            raise ValueError(f"misaligned load at {addr:#x}")
        byte = (word >> (8 * off)) & 0xFF
        half = (word >> (16 * (off >> 1))) & 0xFFFF
        return {0: sext(byte, 8) & MASK, 1: sext(half, 16) & MASK, 2: word,
                4: byte, 5: half}[f3]

    def store(self, addr, value, f3):
        i = self._idx(addr)
        off = addr & 3
        if f3 == 1 and off & 1 or f3 == 2 and off:
            raise ValueError(f"misaligned store at {addr:#x}")
        if f3 == 0:
            mask, data = 0xFF << (8 * off), (value & 0xFF) << (8 * off)
        elif f3 == 1:
            mask, data = 0xFFFF << (16 * (off >> 1)), (value & 0xFFFF) << (16 * (off >> 1))
        else:
            mask, data = MASK, value & MASK
        self.dmem[i] = (self.dmem[i] & ~mask & MASK) | data

    def wr(self, rd, value):
        if rd:
            self.regs[rd] = value & MASK

    # ---- one instruction ----
    def step(self):
        inst = self.imem[(self.pc >> 2) % len(self.imem)]
        if inst == HALT:
            return False
        op = inst & 0x7F
        rd = (inst >> 7) & 0x1F
        f3 = (inst >> 12) & 7
        rs1 = (inst >> 15) & 0x1F
        rs2 = (inst >> 20) & 0x1F
        f7 = inst >> 25
        a, b = self.regs[rs1], self.regs[rs2]
        imm_i = sext(inst >> 20, 12)
        imm_s = sext(((inst >> 25) << 5) | ((inst >> 7) & 0x1F), 12)
        imm_b = sext((((inst >> 31) & 1) << 12) | (((inst >> 7) & 1) << 11) |
                     (((inst >> 25) & 0x3F) << 5) | (((inst >> 8) & 0xF) << 1), 13)
        imm_u = inst & 0xFFFFF000
        imm_j = sext((((inst >> 31) & 1) << 20) | (((inst >> 12) & 0xFF) << 12) |
                     (((inst >> 20) & 1) << 11) | (((inst >> 21) & 0x3FF) << 1), 21)
        next_pc = (self.pc + 4) & MASK

        def alu(f3, x, y, alt):
            sh = y & 31
            if f3 == 0:
                return x - y if alt else x + y
            if f3 == 1:
                return x << sh
            if f3 == 2:
                return int(signed(x) < signed(y))
            if f3 == 3:
                return int((x & MASK) < (y & MASK))
            if f3 == 4:
                return x ^ y
            if f3 == 5:
                return (signed(x) >> sh) if alt else ((x & MASK) >> sh)
            if f3 == 6:
                return x | y
            return x & y

        if op == 0x33:                                   # R-type
            self.wr(rd, alu(f3, a, b, f7 == 0x20))
        elif op == 0x13:                                 # I-type arithmetic
            alt = f3 == 5 and f7 == 0x20                 # srai
            self.wr(rd, alu(f3, a, imm_i & MASK, alt))
        elif op == 0x03:                                 # loads
            self.wr(rd, self.load((a + imm_i) & MASK, f3))
        elif op == 0x23:                                 # stores
            self.store((a + imm_s) & MASK, b, f3)
        elif op == 0x63:                                 # branches
            taken = {0: a == b, 1: a != b, 4: signed(a) < signed(b),
                     5: signed(a) >= signed(b), 6: a < b, 7: a >= b}.get(f3, False)
            if taken:
                next_pc = (self.pc + imm_b) & MASK
        elif op == 0x6F:                                 # jal
            self.wr(rd, self.pc + 4)
            next_pc = (self.pc + imm_j) & MASK
        elif op == 0x67:                                 # jalr
            t = (a + imm_i) & MASK & ~1
            self.wr(rd, self.pc + 4)
            next_pc = t
        elif op == 0x37:                                 # lui
            self.wr(rd, imm_u)
        elif op == 0x17:                                 # auipc
            self.wr(rd, self.pc + imm_u)
        # anything else: nop
        self.pc = next_pc
        self.retired += 1
        return True

    def run(self, max_steps=200000):
        for _ in range(max_steps):
            if not self.step():
                return self
        raise RuntimeError("program did not reach halt")
