# gcd by subtraction and a shift-and-add multiply, called as functions
        li   sp, 0x3F0
        li   a0, 1071
        li   a1, 462
        call gcd
        mv   s0, a0            # gcd(1071, 462) = 21
        li   a0, 1234
        li   a1, -567
        call mul
        mv   s1, a0            # 1234 * -567
        li   a0, 0xFFFF
        li   a1, 0xFFFF
        call mul
        mv   s2, a0
        sw   s0, 0(x0)
        sw   s1, 4(x0)
        sw   s2, 8(x0)
        halt
gcd:    beq  a0, a1, gdone
        blt  a0, a1, gswap
        sub  a0, a0, a1
        j    gcd
gswap:  sub  a1, a1, a0
        j    gcd
gdone:  ret
mul:    addi sp, sp, -4
        sw   s3, 0(sp)
        li   s3, 0
mloop:  beqz a1, mdone
        andi t0, a1, 1
        beqz t0, mskip
        add  s3, s3, a0
mskip:  slli a0, a0, 1
        srli a1, a1, 1
        j    mloop
mdone:  mv   a0, s3
        lw   s3, 0(sp)
        addi sp, sp, 4
        ret
