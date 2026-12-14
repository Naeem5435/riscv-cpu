# Instructions after a taken branch or jump must leave no trace
        li   x1, 1
        li   x20, 0x100
        li   x10, 0
        beq  x1, x1, t1
        addi x10, x10, 1       # flushed
        sw   x1, 0(x20)        # flushed: memory must stay 0
t1:     addi x11, x0, 5
        jal  x0, t2
        addi x10, x10, 2       # flushed
        sw   x1, 4(x20)        # flushed
t2:     auipc x5, 0
        jalr x0, 20(x5)
        addi x10, x10, 4       # flushed
        sw   x1, 8(x20)        # flushed
        addi x10, x10, 8       # skipped
        addi x12, x0, 7
        # branch taken on a value just computed (forwarded into the comparator)
        addi x13, x0, 3
        addi x14, x0, 3
        beq  x13, x14, t3
        addi x10, x10, 16
t3:     # not-taken branches must not flush anything
        bne  x13, x14, bad
        addi x15, x0, 1
        blt  x14, x13, bad
        addi x15, x15, 1
        # taken branch right after a jump target
        jal  x0, t4
t4:     beq  x0, x0, t5
        addi x10, x10, 32
t5:     # loop whose exit branch alternates
        li   x16, 0
        li   x17, 6
loop:   andi x18, x16, 1
        beqz x18, even
        addi x19, x19, 1
        j    next
even:   addi x21, x21, 1
next:   addi x16, x16, 1
        blt  x16, x17, loop
        lw   x22, 0(x20)
        lw   x23, 4(x20)
        lw   x24, 8(x20)
        j    end
bad:    addi x10, x10, 1000
end:    halt
