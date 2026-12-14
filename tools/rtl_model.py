"""Cycle-by-cycle Python copy of the two RTL cores.

Each function below copies one RTL module, signal for signal, and each
clock() copies what the flip-flops do on a rising edge. Running the test
programs through this and comparing with rvsim.py (the ISA reference)
checks the *design* of the datapath, forwarding, stalls and flushes before
any HDL simulator is involved. It cannot find Verilog syntax mistakes;
the testbench on a real simulator does that.

Run: python tools/rtl_model.py
"""
import glob
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from rvasm import assemble   # noqa: E402
from rvsim import RV32I      # noqa: E402

M = 0xFFFFFFFF
HALT, NOP = 0x6F, 0x13

# riscv_pkg
OP_LUI, OP_AUIPC, OP_JAL, OP_JALR = 0x37, 0x17, 0x6F, 0x67
OP_BRANCH, OP_LOAD, OP_STORE, OP_IMM, OP_REG = 0x63, 0x03, 0x23, 0x13, 0x33
(ALU_ADD, ALU_SUB, ALU_SLL, ALU_SLT, ALU_SLTU, ALU_XOR, ALU_SRL, ALU_SRA,
 ALU_OR, ALU_AND, ALU_PASSB) = range(11)
IMM_I, IMM_S, IMM_B, IMM_U, IMM_J = range(5)
WB_MEM, WB_ALU, WB_PC4 = range(3)


def bits(v, hi, lo):
    return (v >> lo) & ((1 << (hi - lo + 1)) - 1)


def s32(v):
    v &= M
    return v - (1 << 32) if v >> 31 else v


# ---------------- combinational modules ----------------
def control_unit(inst, BrEq, BrLT):
    opcode, funct3, inst30 = bits(inst, 6, 0), bits(inst, 14, 12), bits(inst, 30, 30)
    is_rtype = opcode == OP_REG
    alu_arith = {0: ALU_SUB if (is_rtype and inst30) else ALU_ADD, 1: ALU_SLL, 2: ALU_SLT,
                 3: ALU_SLTU, 4: ALU_XOR, 5: ALU_SRA if inst30 else ALU_SRL,
                 6: ALU_OR, 7: ALU_AND}[funct3]
    br_cond = {0: BrEq, 1: 1 - BrEq, 4: BrLT, 5: 1 - BrLT, 6: BrLT, 7: 1 - BrLT}.get(funct3, 0)
    c = dict(ImmSel=IMM_I, BrUn=0, ASel=0, BSel=0, ALUSel=ALU_ADD, MemRW=0, RegWEn=0,
             WBSel=WB_ALU, MemRead=0, Branch=0, Jump=0, UsesRs1=0, UsesRs2=0)
    if opcode == OP_REG:
        c.update(ALUSel=alu_arith, RegWEn=1, UsesRs1=1, UsesRs2=1)
    elif opcode == OP_IMM:
        c.update(ImmSel=IMM_I, BSel=1, ALUSel=alu_arith, RegWEn=1, UsesRs1=1)
    elif opcode == OP_LOAD:
        c.update(ImmSel=IMM_I, BSel=1, ALUSel=ALU_ADD, RegWEn=1, WBSel=WB_MEM, MemRead=1, UsesRs1=1)
    elif opcode == OP_STORE:
        c.update(ImmSel=IMM_S, BSel=1, ALUSel=ALU_ADD, MemRW=1, UsesRs1=1)
    elif opcode == OP_BRANCH:
        c.update(ImmSel=IMM_B, BrUn=bits(funct3, 1, 1), ASel=1, BSel=1, ALUSel=ALU_ADD, Branch=1,
                 UsesRs1=1, UsesRs2=1)
    elif opcode == OP_JAL:
        c.update(ImmSel=IMM_J, ASel=1, BSel=1, ALUSel=ALU_ADD, RegWEn=1, WBSel=WB_PC4, Jump=1)
    elif opcode == OP_JALR:
        c.update(ImmSel=IMM_I, BSel=1, ALUSel=ALU_ADD, RegWEn=1, WBSel=WB_PC4, Jump=1, UsesRs1=1)
    elif opcode == OP_LUI:
        c.update(ImmSel=IMM_U, BSel=1, ALUSel=ALU_PASSB, RegWEn=1)
    elif opcode == OP_AUIPC:
        c.update(ImmSel=IMM_U, ASel=1, BSel=1, ALUSel=ALU_ADD, RegWEn=1)
    c["PCSel"] = c["Jump"] | (c["Branch"] & br_cond)
    return c


def imm_gen(i, sel):
    sgn = bits(i, 31, 31)
    if sel == IMM_I:
        return ((0xFFFFF if sgn else 0) << 12) | bits(i, 31, 20)
    if sel == IMM_S:
        return ((0xFFFFF if sgn else 0) << 12) | (bits(i, 31, 25) << 5) | bits(i, 11, 7)
    if sel == IMM_B:
        return ((0x7FFFF if sgn else 0) << 13) | (sgn << 12) | (bits(i, 7, 7) << 11) | \
               (bits(i, 30, 25) << 5) | (bits(i, 11, 8) << 1)
    if sel == IMM_U:
        return bits(i, 31, 12) << 12
    if sel == IMM_J:
        return ((0x7FF if sgn else 0) << 21) | (sgn << 20) | (bits(i, 19, 12) << 12) | \
               (bits(i, 20, 20) << 11) | (bits(i, 30, 21) << 1)
    return 0   # imm_gen default


def alu_logic(A, B, sel):
    sh = B & 31
    r = {ALU_ADD: A + B, ALU_SUB: A - B, ALU_SLL: A << sh, ALU_SLT: int(s32(A) < s32(B)),
         ALU_SLTU: int(A < B), ALU_XOR: A ^ B, ALU_SRL: A >> sh, ALU_SRA: s32(A) >> sh,
         ALU_OR: A | B, ALU_AND: A & B, ALU_PASSB: B}.get(sel, 0)
    return r & M


def branch_comp(A, B, BrUn):
    return int(A == B), int(A < B) if BrUn else int(s32(A) < s32(B))


class DataMem:
    def __init__(self, depth=1024):
        self.mem = [0] * depth

    def idx(self, addr):
        return (addr >> 2) % len(self.mem)

    def read(self, addr, funct3):
        word, off = self.mem[self.idx(addr)], addr & 3
        rd_byte = (word >> (8 * off)) & 0xFF
        rd_half = (word >> 16) if off & 2 else word & 0xFFFF
        if funct3 == 0:
            return (rd_byte | (0xFFFFFF00 if rd_byte & 0x80 else 0))
        if funct3 == 1:
            return (rd_half | (0xFFFF0000 if rd_half & 0x8000 else 0))
        if funct3 == 4:
            return rd_byte
        if funct3 == 5:
            return rd_half
        return word

    def write(self, addr, funct3, dataW):
        off = addr & 3
        f = funct3 & 3
        if f == 0:
            wr_data = (dataW & 0xFF) * 0x01010101
            wr_mask = 0xFF << (8 * off)
        elif f == 1:
            wr_data = (dataW & 0xFFFF) * 0x00010001
            wr_mask = 0xFFFF0000 if off & 2 else 0x0000FFFF
        else:
            wr_data, wr_mask = dataW, M
        i = self.idx(addr)
        self.mem[i] = (self.mem[i] & ~wr_mask & M) | (wr_data & wr_mask)


def load_imem(words, depth=1024):
    imem = [NOP] * depth
    imem[:len(words)] = words
    return imem


# ---------------- single-cycle core ----------------
def run_single_cycle(words, timeout=20000):
    imem, dmem, regs, pc = load_imem(words), DataMem(), [0] * 32, 0
    for cycle in range(1, timeout + 1):
        # combinational, from the current state
        inst = imem[(pc >> 2) % len(imem)]
        rs1, rs2, rd = bits(inst, 19, 15), bits(inst, 24, 20), bits(inst, 11, 7)
        data1 = 0 if rs1 == 0 else regs[rs1]
        data2 = 0 if rs2 == 0 else regs[rs2]
        c0 = control_unit(inst, 0, 0)
        BrEq, BrLT = branch_comp(data1, data2, c0["BrUn"])
        c = control_unit(inst, BrEq, BrLT)
        imm = imm_gen(inst, c["ImmSel"])
        alu_out = alu_logic(pc if c["ASel"] else data1, imm if c["BSel"] else data2, c["ALUSel"])
        mem_rdata = dmem.read(alu_out, bits(inst, 14, 12))
        pc4 = (pc + 4) & M
        wb = {WB_MEM: mem_rdata, WB_PC4: pc4}.get(c["WBSel"], alu_out)
        pc_next = (alu_out & ~1 & M) if c["PCSel"] else pc4
        # rising edge
        if c["RegWEn"] and rd:
            regs[rd] = wb
        if c["MemRW"]:
            dmem.write(alu_out, bits(inst, 14, 12), data2)
        pc = pc_next
        # testbench looks at the fetched instruction after the edge
        if imem[(pc >> 2) % len(imem)] == HALT:
            return regs, dmem.mem, cycle
    return regs, dmem.mem, None


# ---------------- pipelined core ----------------
def run_pipeline(words, timeout=20000, trace=False):
    imem, dmem, regs = load_imem(words), DataMem(), [0] * 32
    zero_ctrl = dict(ASel=0, BSel=0, ALUSel=0, BrUn=0, Branch=0, Jump=0, MemRW=0, MemRead=0,
                     RegWEn=0, WBSel=0)
    pc = 0
    ifid = dict(pc=0, ir=0)
    idex = dict(pc=0, ir=0, rs1=0, rs2=0, imm=0, **zero_ctrl)
    exmem = dict(alu=0, sd=0, pc4=0, ir=0, MemRW=0, MemRead=0, RegWEn=0, WBSel=0)
    memwb = dict(alu=0, mrd=0, pc4=0, ir=0, RegWEn=0, WBSel=0)
    stalls = flushes = 0

    for cycle in range(1, timeout + 1):
        # ---- WB ----
        rd_wb = bits(memwb["ir"], 11, 7)
        RegWEn_wb = memwb["RegWEn"]
        wb_data = {WB_MEM: memwb["mrd"], WB_PC4: memwb["pc4"]}.get(memwb["WBSel"], memwb["alu"])

        # ---- MEM ----
        rd_mem, rs2_mem = bits(exmem["ir"], 11, 7), bits(exmem["ir"], 24, 20)
        mem_writes = exmem["RegWEn"] and rd_mem != 0
        wb_writes = RegWEn_wb and rd_wb != 0
        fwd_store = wb_writes and rd_wb == rs2_mem
        store_data = wb_data if fwd_store else exmem["sd"]
        mem_rdata = dmem.read(exmem["alu"], bits(exmem["ir"], 14, 12))

        # ---- EX ----
        ir_ex = idex["ir"]
        rs1_ex, rs2_ex, rd_ex = bits(ir_ex, 19, 15), bits(ir_ex, 24, 20), bits(ir_ex, 11, 7)

        def fwd(rs):
            if mem_writes and rd_mem == rs:
                return 1
            if wb_writes and rd_wb == rs:
                return 2
            return 0
        fwd_from_mem = exmem["pc4"] if exmem["WBSel"] == WB_PC4 else exmem["alu"]
        rs1_val = {1: fwd_from_mem, 2: wb_data}.get(fwd(rs1_ex), idex["rs1"])
        rs2_val = {1: fwd_from_mem, 2: wb_data}.get(fwd(rs2_ex), idex["rs2"])
        BrEq, BrLT = branch_comp(rs1_val, rs2_val, idex["BrUn"])
        f3 = bits(ir_ex, 14, 12)
        br_cond = {0: BrEq, 1: 1 - BrEq, 4: BrLT, 5: 1 - BrLT, 6: BrLT, 7: 1 - BrLT}.get(f3, 0)
        alu_ex = alu_logic(idex["pc"] if idex["ASel"] else rs1_val,
                           idex["imm"] if idex["BSel"] else rs2_val, idex["ALUSel"])
        pc4_ex = (idex["pc"] + 4) & M
        redirect = idex["Jump"] or (idex["Branch"] and br_cond)
        target = alu_ex & ~1 & M

        # ---- ID ----
        ir_id = ifid["ir"]
        c = control_unit(ir_id, 0, 0)
        rs1_id, rs2_id = bits(ir_id, 19, 15), bits(ir_id, 24, 20)

        def rf_read(rs):            # reg_file with BYPASS = 1
            if rs == 0:
                return 0
            return wb_data if (RegWEn_wb and rd_wb == rs) else regs[rs]
        rs1_data, rs2_data = rf_read(rs1_id), rf_read(rs2_id)
        imm_id = imm_gen(ir_id, c["ImmSel"])

        # ---- hazard unit ----
        stall = idex["MemRead"] and rd_ex != 0 and \
            ((c["UsesRs1"] and rd_ex == rs1_id) or (c["UsesRs2"] and rd_ex == rs2_id))
        PCWrite = (not stall) or redirect
        IFIDWrite = not stall
        IFID_flush = redirect
        IDEX_flush = redirect or stall
        stalls += bool(stall)
        flushes += bool(redirect)

        # ---- IF ----
        inst_if = imem[(pc >> 2) % len(imem)]
        pc_next = target if redirect else (pc + 4) & M

        if trace:
            print(f"{cycle:4d} pc={pc:04x} id={ir_id:08x} ex={ir_ex:08x} mem={exmem['ir']:08x} "
                  f"wb={memwb['ir']:08x} stall={int(bool(stall))} redir={int(bool(redirect))}")

        # ---- rising edge ----
        if RegWEn_wb and rd_wb:
            regs[rd_wb] = wb_data
        if exmem["MemRW"]:
            dmem.write(exmem["alu"], bits(exmem["ir"], 14, 12), store_data)
        new_memwb = dict(alu=exmem["alu"], mrd=mem_rdata, pc4=exmem["pc4"], ir=exmem["ir"],
                         RegWEn=exmem["RegWEn"], WBSel=exmem["WBSel"])
        new_exmem = dict(alu=alu_ex, sd=rs2_val, pc4=pc4_ex, ir=ir_ex, MemRW=idex["MemRW"],
                         MemRead=idex["MemRead"], RegWEn=idex["RegWEn"], WBSel=idex["WBSel"])
        if IDEX_flush:
            new_idex = dict(pc=0, ir=0, rs1=0, rs2=0, imm=0, **zero_ctrl)
        else:
            new_idex = dict(pc=ifid["pc"], ir=ir_id, rs1=rs1_data, rs2=rs2_data, imm=imm_id,
                            ASel=c["ASel"], BSel=c["BSel"], ALUSel=c["ALUSel"], BrUn=c["BrUn"],
                            Branch=c["Branch"], Jump=c["Jump"], MemRW=c["MemRW"],
                            MemRead=c["MemRead"], RegWEn=c["RegWEn"], WBSel=c["WBSel"])
        if IFID_flush:
            new_ifid = dict(pc=0, ir=0)
        elif IFIDWrite:
            new_ifid = dict(pc=pc, ir=inst_if)
        else:
            new_ifid = ifid
        if PCWrite:
            pc = pc_next
        ifid, idex, exmem, memwb = new_ifid, new_idex, new_exmem, new_memwb

        if memwb["ir"] == HALT:
            return regs, dmem.mem, cycle, stalls, flushes
    return regs, dmem.mem, None, stalls, flushes


def main():
    bad = 0
    print(f"{'program':22s} {'1-cycle':>8s} {'pipeline':>9s} {'stalls':>7s} {'flushes':>8s}  result")
    for path in sorted(glob.glob(os.path.join(os.path.dirname(HERE), "programs", "*.s"))):
        name = os.path.splitext(os.path.basename(path))[0]
        words = assemble(open(path, encoding="utf-8").read())
        ref = RV32I(words).run()
        sc_regs, sc_mem, sc_cyc = run_single_cycle(words)
        pl_regs, pl_mem, pl_cyc, st, fl = run_pipeline(words)
        problems = []
        for core, regs, mem, cyc in (("single-cycle", sc_regs, sc_mem, sc_cyc),
                                     ("pipeline", pl_regs, pl_mem, pl_cyc)):
            if cyc is None:
                problems.append(f"{core}: no halt")
                continue
            for r in range(32):
                if regs[r] != ref.regs[r]:
                    problems.append(f"{core}: x{r}={regs[r]:08x} want {ref.regs[r]:08x}")
            for i in range(len(mem)):
                if mem[i] != ref.dmem[i]:
                    problems.append(f"{core}: mem[{i}]={mem[i]:08x} want {ref.dmem[i]:08x}")
        print(f"{name:22s} {sc_cyc!s:>8s} {pl_cyc!s:>9s} {st:7d} {fl:8d}  "
              f"{'ok' if not problems else 'MISMATCH'}")
        for p in problems[:6]:
            print("    " + p)
        bad += bool(problems)
    print("all programs match the reference" if not bad else f"{bad} programs mismatch")
    return bad


if __name__ == "__main__":
    sys.exit(1 if main() else 0)
