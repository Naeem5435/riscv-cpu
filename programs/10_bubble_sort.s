# Fill 16 words with a scrambled sequence, then bubble sort them in place
        li   x1, 0x300         # array base
        li   x2, 16            # n
        li   x3, 7             # value = 7, step by 11 mod 32, minus 10
        li   x4, 0
fill:   slli x5, x4, 2
        add  x5, x5, x1
        addi x6, x3, -10
        sw   x6, 0(x5)
        addi x3, x3, 11
        andi x3, x3, 31
        addi x4, x4, 1
        blt  x4, x2, fill
        addi x7, x2, -1        # outer loop count
outer:  li   x8, 0
        mv   x9, x1
inner:  lw   x10, 0(x9)
        lw   x11, 4(x9)
        ble  x10, x11, noswap
        sw   x11, 0(x9)
        sw   x10, 4(x9)
noswap: addi x9, x9, 4
        addi x8, x8, 1
        blt  x8, x7, inner
        addi x7, x7, -1
        bgtz x7, outer
        lw   x20, 0(x1)        # smallest
        lw   x21, 60(x1)       # largest
        halt
