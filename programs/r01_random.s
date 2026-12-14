# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, 2147483647
        li   x2, -2147483648
        li   x3, 398
        li   x4, 1
        li   x5, -1
        li   x6, -1
        li   x7, -4259
        lui   x5, 863444
        sw    x7, 76(x8)
        or    x3, x4, x2
        auipc x1, 884718
        jal   x5, L0
L0:
        lh    x7, 160(x8)
        srai  x6, x2, 22
        bgeu  x4, x7, L1
        bge   x6, x1, L2
        lhu   x4, 164(x8)
L1:
        slt   x5, x1, x6
        or    x3, x1, x4
L2:
        lbu   x2, 24(x8)
        bgeu  x2, x2, L3
        andi  x6, x1, 1103
        bltu  x3, x5, L4
        auipc x4, 726081
L3:
        sra   x2, x1, x3
        bge   x2, x4, L5
L4:
        slli  x3, x3, 4
        bltu  x5, x3, L6
L5:
L6:
        sub   x7, x4, x7
        ori   x7, x5, -466
        xor   x1, x1, x5
        sub   x3, x3, x6
        lw    x1, 232(x8)
        jal   x5, L7
        sb    x7, 162(x8)
        slti  x6, x5, 477
L7:
        xori  x6, x2, -1702
        lb    x4, 64(x8)
        sub   x4, x7, x4
        sub   x5, x6, x6
        lhu   x2, 220(x8)
        and   x1, x6, x7
        bltu  x6, x2, L8
L8:
        bge   x4, x7, L9
L9:
        lw    x2, 72(x8)
        sra   x2, x7, x1
        slt   x4, x2, x5
        sb    x3, 110(x8)
        auipc x9, 0
        jalr  x7, 12(x9)
        addi  x7, x0, 36   # skipped
        sltiu x3, x3, 163
        add   x3, x5, x1
        addi  x1, x1, -1685
        slli  x4, x4, 24
        sltu  x3, x6, x7
        lw    x7, 180(x8)
        xori  x2, x5, -1749
        lhu   x1, 146(x8)
        lhu   x7, 146(x8)
        sh    x1, 236(x8)
        xor   x1, x2, x3
        addi  x4, x1, -1556
        lbu   x4, 134(x8)
        slt   x4, x5, x2
        addi  x5, x5, 1750
        srl   x7, x1, x6
        sh    x5, 178(x8)
        sw    x6, 236(x8)
        ori   x3, x1, 1328
        xori  x3, x1, 1249
        blt   x7, x3, L10
        lb    x6, 17(x8)
        blt   x6, x4, L11
L10:
        addi  x5, x2, 1310
L11:
        sw    x2, 228(x8)
        add   x1, x5, x5
        xor   x6, x3, x3
        blt   x1, x1, L12
        srl   x4, x7, x1
L12:
        lw    x3, 168(x8)
        srai  x1, x4, 24
        sb    x2, 119(x8)
        or    x7, x3, x4
        sltu  x2, x5, x7
        xori  x2, x4, -297
        srl   x2, x7, x7
        blt   x2, x4, L13
        jal   x3, L14
L13:
L14:
        sb    x2, 88(x8)
        bge   x1, x3, L15
        srli  x3, x4, 17
L15:
        xori  x6, x6, 879
        auipc x5, 825922
        srli  x5, x5, 13
        and   x2, x1, x3
        lbu   x1, 97(x8)
        ori   x5, x1, 103
        beq   x5, x6, L16
L16:
        bge   x4, x4, L17
        andi  x2, x3, 931
        auipc x1, 647389
L17:
        jal   x7, L18
        sh    x1, 170(x8)
        slli  x1, x7, 7
L18:
        sll   x6, x2, x3
        ori   x4, x3, 396
        bltu  x6, x7, L19
L19:
        bgeu  x6, x3, L20
        srl   x2, x5, x5
        sb    x2, 137(x8)
        slti  x4, x4, -1085
L20:
        lui   x2, 427495
        xor   x3, x6, x5
        auipc x3, 91253
        lbu   x6, 59(x8)
        lhu   x4, 94(x8)
        sll   x2, x1, x1
        bltu  x7, x4, L21
        xor   x3, x5, x7
        bge   x4, x4, L22
L21:
L22:
        add   x1, x2, x4
        sll   x4, x2, x4
        lw    x5, 180(x8)
        srli  x7, x4, 29
        sw    x1, 64(x8)
        lui   x5, 1029383
        and   x1, x6, x5
        sub   x5, x4, x6
        add   x1, x3, x3
        sh    x6, 30(x8)
        lh    x7, 64(x8)
        xor   x6, x3, x7
        sh    x3, 32(x8)
        add   x4, x1, x6
        lhu   x3, 98(x8)
        lw    x7, 60(x8)
        addi  x6, x7, 960
        srli  x2, x7, 24
        and   x6, x6, x7
        xori  x3, x4, 170
        or    x6, x2, x2
        blt   x1, x3, L23
        slti  x4, x6, 521
        sll   x6, x4, x6
L23:
        slti  x4, x6, 1311
        sb    x2, 161(x8)
        jal   x3, L24
        lbu   x7, 115(x8)
L24:
        lh    x6, 98(x8)
        slli  x5, x4, 6
        sb    x4, 195(x8)
        srai  x1, x1, 17
        beq   x5, x3, L25
L25:
        blt   x1, x5, L26
        sra   x1, x5, x2
        or    x5, x4, x2
L26:
        lui   x3, 18904
        xor   x2, x5, x6
        halt
