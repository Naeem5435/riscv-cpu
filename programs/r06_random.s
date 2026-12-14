# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, -4290
        li   x2, 123
        li   x3, -2829
        li   x4, 2147483647
        li   x5, -1
        li   x6, 2147483647
        li   x7, 2147483647
        slt   x2, x5, x1
        or    x5, x6, x7
        blt   x6, x6, L0
        bge   x1, x4, L1
        xor   x5, x5, x2
        add   x7, x6, x4
L0:
        lw    x5, 164(x8)
L1:
        sltiu x4, x3, 297
        or    x2, x7, x6
        lh    x3, 134(x8)
        ori   x7, x1, 596
        ori   x5, x6, -409
        lb    x1, 187(x8)
        lw    x5, 172(x8)
        bge   x6, x5, L2
        lhu   x4, 52(x8)
        addi  x3, x2, -1147
        srli  x2, x6, 10
L2:
        lui   x4, 290135
        slli  x2, x2, 22
        sll   x5, x2, x4
        add   x6, x1, x6
        lw    x0, 168(x8)
        auipc x2, 419859
        lbu   x4, 75(x8)
        sub   x6, x6, x6
        sb    x7, 123(x8)
        auipc x9, 0
        jalr  x1, 12(x9)
        addi  x5, x0, 64   # skipped
        and   x1, x7, x5
        auipc x9, 0
        jalr  x7, 16(x9)
        addi  x1, x0, 75   # skipped
        addi  x4, x0, 45   # skipped
        srli  x2, x5, 5
        sb    x2, 118(x8)
        and   x6, x2, x6
        srli  x5, x2, 31
        and   x2, x5, x2
        sb    x7, 5(x8)
        sltiu x1, x3, 1701
        bne   x4, x5, L3
        andi  x2, x3, 786
        andi  x7, x6, -703
        sw    x3, 208(x8)
L3:
        and   x7, x2, x1
        beq   x2, x5, L4
L4:
        lhu   x2, 68(x8)
        andi  x6, x5, -624
        bge   x3, x6, L5
        sb    x6, 207(x8)
L5:
        slt   x2, x1, x2
        jal   x7, L6
        ori   x4, x6, 1427
L6:
        blt   x3, x5, L7
        xori  x5, x7, 1974
        jal   x3, L8
L8:
        add   x5, x2, x5
L7:
        and   x1, x1, x6
        auipc x1, 191655
        sb    x3, 136(x8)
        sw    x6, 232(x8)
        bge   x2, x5, L9
        auipc x5, 228184
        sw    x0, 92(x8)
        srai  x1, x2, 20
L9:
        xor   x3, x2, x7
        lh    x1, 4(x8)
        xori  x4, x4, -1800
        auipc x1, 476226
        sub   x4, x3, x4
        lh    x7, 108(x8)
        or    x2, x5, x3
        lw    x7, 76(x8)
        lbu   x4, 150(x8)
        sltu  x4, x5, x3
        sb    x3, 37(x8)
        ori   x5, x7, -1841
        jal   x2, L10
        lb    x5, 84(x8)
L10:
        or    x4, x5, x3
        bltu  x5, x4, L11
L11:
        and   x3, x3, x7
        lui   x1, 998444
        sltiu x7, x3, -1767
        sra   x6, x5, x1
        sb    x3, 112(x8)
        bltu  x1, x6, L12
        lw    x1, 56(x8)
L12:
        sw    x3, 240(x8)
        bge   x7, x4, L13
L13:
        sltiu x6, x7, -1471
        slti  x2, x5, 1333
        slli  x2, x1, 24
        lui   x6, 419676
        lw    x6, 140(x8)
        auipc x9, 0
        jalr  x4, 12(x9)
        addi  x1, x0, 58   # skipped
        or    x3, x4, x1
        sb    x2, 63(x8)
        sra   x6, x7, x6
        xor   x0, x1, x6
        lhu   x5, 92(x8)
        srai  x4, x4, 12
        srai  x5, x0, 12
        lbu   x6, 111(x8)
        slt   x2, x5, x6
        slli  x1, x6, 29
        lw    x1, 168(x8)
        jal   x4, L14
        addi  x1, x3, 1667
L14:
        lui   x7, 798227
        lh    x6, 248(x8)
        andi  x3, x7, 770
        sub   x1, x5, x6
        slli  x1, x3, 5
        sh    x6, 146(x8)
        and   x3, x6, x5
        or    x6, x3, x3
        add   x7, x6, x3
        slti  x2, x5, -1575
        addi  x2, x7, -1014
        xori  x1, x1, 944
        sll   x4, x7, x3
        sltu  x6, x2, x7
        sub   x1, x3, x3
        auipc x9, 0
        jalr  x1, 20(x9)
        addi  x6, x0, 37   # skipped
        addi  x1, x0, 6   # skipped
        addi  x3, x0, 74   # skipped
        lh    x2, 254(x8)
        addi  x3, x6, -1335
        or    x1, x7, x2
        srai  x5, x7, 19
        sb    x3, 255(x8)
        slt   x2, x3, x5
        sll   x4, x7, x2
        add   x5, x6, x4
        slt   x1, x5, x5
        andi  x1, x5, 284
        addi  x4, x1, 967
        xori  x5, x4, 1427
        bne   x7, x4, L15
L15:
        lh    x4, 16(x8)
        lhu   x7, 64(x8)
        sb    x7, 5(x8)
        srl   x4, x2, x4
        sll   x2, x1, x6
        srli  x4, x4, 22
        auipc x9, 0
        jalr  x5, 12(x9)
        addi  x7, x0, 1   # skipped
        sltu  x7, x4, x5
        lhu   x5, 100(x8)
        sll   x7, x6, x5
        ori   x1, x5, -144
        bgeu  x5, x5, L16
        blt   x3, x2, L17
        add   x3, x2, x3
L16:
L17:
        lw    x2, 228(x8)
        halt
