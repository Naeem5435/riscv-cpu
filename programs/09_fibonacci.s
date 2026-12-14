# First 20 Fibonacci numbers stored to memory at 0x200, sum in x10
        li   x1, 0
        li   x2, 1
        li   x3, 0x200
        li   x4, 20
        li   x10, 0
loop:   sw   x1, 0(x3)
        add  x10, x10, x1
        add  x5, x1, x2
        mv   x1, x2
        mv   x2, x5
        addi x3, x3, 4
        addi x4, x4, -1
        bnez x4, loop
        halt
