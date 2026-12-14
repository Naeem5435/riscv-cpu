"""Checks for the assembler and the reference model. Run: python tools/test_tools.py"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from rvasm import assemble, AsmError          # noqa: E402
from rvsim import RV32I                       # noqa: E402

# Encodings checked against the RISC-V spec / GNU objdump output.
KNOWN = [
    ("addi x1, x0, 1",      0x00100093),
    ("add x3, x1, x2",      0x002081B3),
    ("sub x3, x1, x2",      0x402081B3),
    ("addi sp, sp, -16",    0xFF010113),
    ("sw ra, 12(sp)",       0x00112623),
    ("lw ra, 12(sp)",       0x00C12083),
    ("ret",                 0x00008067),
    ("lui a0, 0x10000",     0x10000537),
    ("srai a0, a0, 1",      0x40155513),
    ("jalr x1, 100(x5)",    0x064280E7),   # rd=1, rs1=5, imm=100
    ("lw x4, 100(x7)",      0x0643A203),
    ("jal x0, 0",           0x0000006F),
    ("jal x1, 8",           0x008000EF),
    ("beq x0, x0, -4",      0xFE000EE3),
    ("beq x1, x2, 8",       0x00208463),
    ("nop",                 0x00000013),
]


def check_known():
    bad = 0
    for src, want in KNOWN:
        got = assemble(src)[0]
        if got != want:
            print(f"  FAIL  {src:22s} got {got:08x} want {want:08x}")
            bad += 1
    print(f"encodings: {len(KNOWN) - bad}/{len(KNOWN)} correct")
    return bad


def run(src):
    return RV32I(assemble(src)).run()


def check_programs():
    bad = 0

    def expect(name, cond):
        nonlocal bad
        if not cond:
            print(f"  FAIL  {name}")
            bad += 1

    # li covers small, negative and large constants, including the lui/addi carry case
    cpu = run("""
        li x1, 5
        li x2, -1
        li x3, 0x12345678
        li x4, 0x800
        li x5, 0xFFFFF800
        li x6, 0x7FFFFFFF
        li x7, 0x80000000
        halt""")
    expect("li", cpu.regs[1:8] == [5, 0xFFFFFFFF, 0x12345678, 0x800, 0xFFFFF800,
                                   0x7FFFFFFF, 0x80000000])

    # arithmetic edge cases
    cpu = run("""
        li x1, -8
        li x2, 3
        sra x3, x1, x2
        srl x4, x1, x2
        slt x5, x1, x2
        sltu x6, x1, x2
        sll x7, x2, x2
        addi x8, x0, -2048
        srai x9, x1, 31
        sltiu x10, x2, -1
        halt""")
    expect("alu", cpu.regs[3:11] == [0xFFFFFFFF, 0x1FFFFFFF, 1, 0, 24, 0xFFFFF800,
                                    0xFFFFFFFF, 1])

    # bytes and halves
    cpu = run("""
        li x1, 0x80FF7F01
        sw x1, 0(x0)
        lb x2, 0(x0)
        lb x3, 1(x0)
        lbu x4, 2(x0)
        lb x5, 3(x0)
        lh x6, 2(x0)
        lhu x7, 2(x0)
        li x8, 0xAB
        sb x8, 5(x0)
        li x9, 0x1234
        sh x9, 6(x0)
        lw x10, 4(x0)
        halt""")
    expect("load/store", cpu.regs[2:8] == [1, 0x7F, 0xFF, 0xFFFFFF80, 0xFFFF80FF, 0x80FF]
           and cpu.regs[10] == 0x1234AB00)

    # loop: sum 1..10, then call/return
    cpu = run("""
        li x5, 0
        li x2, 1
        li x3, 11
    loop:
        add x5, x5, x2
        addi x2, x2, 1
        bne x2, x3, loop
        call f
        j end
    f:  addi x4, x5, 100
        ret
    end:
        halt""")
    expect("loop/call", cpu.regs[5] == 55 and cpu.regs[4] == 155 and cpu.regs[1] == 0x1C)

    # jalr clears bit 0, and auipc
    cpu = run("""
        auipc x1, 0
        addi x2, x0, 13
        jalr x3, 0(x2)
        addi x5, x0, 1
        halt""")
    # jalr target 13 -> 12, which is 'addi x5', not skipped
    expect("jalr bit0/auipc", cpu.regs[1] == 0 and cpu.regs[3] == 12 and cpu.regs[5] == 1)

    # assembler errors are caught
    for src in ("addi x1, x0, 4096", "lw x1, 2048(x2)", "slli x1, x1, 32", "foo x1", "add x1, x2"):
        try:
            assemble(src)
            expect(f"error for '{src}'", False)
        except AsmError:
            pass

    print(f"programs: {'all passed' if not bad else str(bad) + ' failed'}")
    return bad


if __name__ == "__main__":
    total = check_known() + check_programs()
    sys.exit(1 if total else 0)
