# Back-to-back register dependences that need forwarding or a stall
        li   x1, 1
        li   x2, 2
        add  x3, x1, x2        # EX/MEM -> EX on both operands
        add  x4, x3, x3
        add  x5, x4, x1        # x4 one back, x1 far back
        add  x6, x3, x5        # x3 two back (MEM/WB), x5 one back
        add  x1, x1, x2        # chain on the same register:
        add  x1, x1, x2        # the newest value must win
        add  x1, x1, x2
        sub  x7, x1, x6
        # write back and decode in the same cycle (register file bypass)
        addi x8, x0, 9
        nop
        nop
        add  x9, x8, x8
        # load-use: needs one stall
        li   x20, 0x80
        sw   x9, 0(x20)
        lw   x10, 0(x20)
        add  x11, x10, x10
        lw   x12, 0(x20)
        addi x13, x12, 1
        lw   x14, 0(x20)
        nop
        add  x15, x14, x14     # load two back: forward, no stall
        # load then store of the loaded value (forwarded in MEM)
        lw   x16, 0(x20)
        sw   x16, 4(x20)
        lw   x17, 4(x20)
        # load gives the address of the next store and load
        li   x18, 0x90
        sw   x18, 8(x20)
        lw   x19, 8(x20)
        sw   x2, 0(x19)
        lw   x21, 0(x19)
        # load straight into a branch
        lw   x22, 0(x20)
        beq  x22, x9, h1
        addi x23, x0, 99
h1:     addi x23, x23, 1
        # load straight into jalr
        auipc x24, 0
        addi x24, x24, 20
        sw   x24, 12(x20)
        lw   x25, 12(x20)
        jalr x26, 0(x25)
        addi x23, x23, 50      # this is the jalr target
        # results written to x0 must not be forwarded
        addi x0, x0, 5
        add  x27, x0, x0
        lw   x0, 0(x20)
        add  x28, x0, x2
        # store data from an instruction one and two back
        addi x29, x0, 0x55
        sw   x29, 16(x20)
        addi x30, x0, 0x66
        nop
        sw   x30, 20(x20)
        lw   x31, 16(x20)
        lw   x5, 20(x20)
        halt
