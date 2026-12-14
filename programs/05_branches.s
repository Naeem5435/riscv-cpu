# Each branch, taken and not taken. x10 counts correct paths, x11 counts wrong ones.
        li   x1, -1
        li   x2, 1
        li   x3, 1
        li   x10, 0
        li   x11, 0
        beq  x2, x3, b1
        addi x11, x11, 1
b1:     addi x10, x10, 1
        beq  x1, x2, bad
        addi x10, x10, 1
        bne  x1, x2, b2
        addi x11, x11, 1
b2:     addi x10, x10, 1
        bne  x2, x3, bad
        addi x10, x10, 1
        blt  x1, x2, b3        # -1 < 1 signed
        addi x11, x11, 1
b3:     addi x10, x10, 1
        blt  x2, x1, bad
        addi x10, x10, 1
        bge  x2, x1, b4
        addi x11, x11, 1
b4:     addi x10, x10, 1
        bge  x2, x3, b5        # equal counts as >=
        addi x11, x11, 1
b5:     addi x10, x10, 1
        bge  x1, x2, bad
        addi x10, x10, 1
        bltu x2, x1, b6        # 1 < 0xFFFFFFFF unsigned
        addi x11, x11, 1
b6:     addi x10, x10, 1
        bltu x1, x2, bad
        addi x10, x10, 1
        bgeu x1, x2, b7
        addi x11, x11, 1
b7:     addi x10, x10, 1
        bgeu x2, x1, bad
        addi x10, x10, 1
        # backward branch: count down from 5
        li   x12, 5
        li   x13, 0
loop:   addi x13, x13, 2
        addi x12, x12, -1
        bnez x12, loop
        j    end
bad:    addi x11, x11, 100
end:    halt
