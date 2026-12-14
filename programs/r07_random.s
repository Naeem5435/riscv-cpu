# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, 1641
        li   x2, 1
        li   x3, -2147483648
        li   x4, 2147483647
        li   x5, 1
        li   x6, 830
        li   x7, -614
        xor   x5, x6, x2
        blt   x6, x4, L0
        sll   x6, x5, x5
L0:
        sh    x1, 198(x8)
        or    x5, x2, x2
        addi  x4, x7, 1581
        add   x3, x2, x1
        bltu  x4, x3, L1
        ori   x1, x4, 920
L1:
        xori  x2, x4, 1354
        srai  x5, x4, 18
        and   x5, x7, x2
        sw    x3, 0(x8)
        slti  x3, x6, -692
        xori  x4, x1, 1135
        sltiu x6, x2, -1397
        srai  x4, x1, 9
        lh    x7, 232(x8)
        bne   x2, x6, L2
L2:
        addi  x2, x4, -1215
        sra   x6, x4, x1
        lb    x6, 114(x8)
        jal   x7, L3
        auipc x4, 232570
        addi  x6, x1, -1651
L3:
        slt   x6, x5, x4
        bge   x4, x1, L4
L4:
        bne   x3, x6, L5
        sll   x7, x2, x5
        slti  x7, x1, -1641
L5:
        sb    x6, 221(x8)
        or    x3, x7, x7
        slt   x5, x3, x6
        bne   x2, x1, L6
        sw    x2, 192(x8)
L6:
        xor   x1, x7, x3
        ori   x1, x1, 1563
        lw    x6, 76(x8)
        jal   x4, L7
        slti  x3, x4, -222
L7:
        xori  x4, x1, 128
        xor   x3, x5, x5
        lhu   x0, 178(x8)
        auipc x6, 600997
        lbu   x5, 99(x8)
        sll   x7, x7, x2
        slt   x2, x4, x1
        or    x3, x6, x6
        sll   x1, x7, x3
        bltu  x4, x4, L8
L8:
        sh    x1, 212(x8)
        slti  x6, x1, 541
        sb    x4, 65(x8)
        xori  x7, x5, -996
        slti  x1, x6, 525
        bne   x5, x6, L9
        sb    x1, 175(x8)
        lhu   x3, 178(x8)
L9:
        ori   x7, x4, 400
        sw    x7, 212(x8)
        sub   x1, x6, x2
        sltu  x6, x3, x7
        xori  x3, x4, 149
        lw    x6, 224(x8)
        lw    x6, 52(x8)
        lbu   x5, 152(x8)
        srai  x3, x1, 11
        sltiu x3, x2, -1235
        sltu  x4, x7, x2
        xor   x3, x5, x7
        sh    x6, 10(x8)
        sll   x6, x4, x6
        srli  x1, x6, 29
        add   x2, x4, x7
        srai  x2, x4, 27
        lbu   x1, 92(x8)
        lhu   x7, 106(x8)
        auipc x9, 0
        jalr  x4, 16(x9)
        addi  x2, x0, 4   # skipped
        addi  x2, x0, 85   # skipped
        slt   x6, x1, x2
        andi  x3, x2, -925
        jal   x3, L10
        srl   x4, x3, x2
        bge   x6, x3, L11
L10:
        lb    x5, 165(x8)
L11:
        xori  x5, x6, -119
        slli  x4, x3, 27
        srl   x7, x6, x4
        lbu   x2, 56(x8)
        sub   x4, x2, x6
        jal   x7, L12
        slti  x5, x2, -1831
L12:
        sltu  x5, x7, x2
        slli  x4, x4, 18
        sh    x4, 196(x8)
        lbu   x5, 173(x8)
        srli  x7, x2, 17
        sra   x4, x2, x3
        andi  x3, x1, 228
        sh    x7, 136(x8)
        srli  x7, x6, 11
        and   x1, x4, x2
        slti  x1, x5, 595
        bltu  x1, x4, L13
        srai  x7, x6, 25
        sltiu x1, x0, -50
L13:
        blt   x2, x3, L14
L14:
        auipc x9, 0
        jalr  x3, 16(x9)
        addi  x5, x0, 42   # skipped
        addi  x3, x0, 37   # skipped
        xori  x1, x5, 1619
        slt   x7, x6, x6
        sh    x6, 172(x8)
        ori   x1, x1, -413
        lb    x4, 241(x8)
        lb    x7, 38(x8)
        and   x6, x4, x7
        sb    x3, 76(x8)
        srli  x5, x6, 18
        bge   x2, x3, L15
L15:
        srai  x4, x2, 29
        jal   x4, L16
L16:
        slt   x5, x1, x5
        or    x2, x2, x1
        sh    x1, 210(x8)
        sh    x7, 152(x8)
        addi  x7, x3, 574
        sb    x5, 8(x8)
        sltu  x2, x5, x4
        slti  x1, x5, -1138
        auipc x9, 0
        jalr  x6, 12(x9)
        addi  x3, x0, 31   # skipped
        beq   x3, x2, L17
        jal   x1, L18
        lb    x7, 87(x8)
L17:
L18:
        sb    x4, 23(x8)
        lb    x6, 162(x8)
        lhu   x7, 196(x8)
        auipc x9, 0
        jalr  x5, 16(x9)
        addi  x1, x0, 91   # skipped
        addi  x7, x0, 14   # skipped
        ori   x1, x5, -730
        slli  x5, x7, 20
        slti  x4, x3, 1865
        xori  x6, x2, -1138
        srl   x4, x4, x5
        lbu   x5, 172(x8)
        srl   x2, x7, x1
        sltu  x6, x7, x1
        andi  x7, x2, 1801
        lbu   x7, 165(x8)
        bgeu  x2, x4, L19
        sw    x2, 96(x8)
        sra   x3, x6, x3
        beq   x2, x1, L20
L19:
L20:
        lh    x1, 82(x8)
        halt
