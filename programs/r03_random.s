# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, 1
        li   x2, -2147483648
        li   x3, 0
        li   x4, -2987
        li   x5, -2147483648
        li   x6, 0
        li   x7, 2645498853
        andi  x3, x4, 601
        slt   x2, x5, x2
        sltiu x2, x5, 1063
        xor   x4, x4, x3
        sw    x3, 196(x8)
        srai  x7, x2, 12
        lw    x2, 36(x8)
        bge   x3, x7, L0
L0:
        sw    x4, 220(x8)
        blt   x1, x7, L1
        sb    x5, 217(x8)
        sub   x1, x6, x1
L1:
        lbu   x1, 56(x8)
        auipc x9, 0
        jalr  x1, 12(x9)
        addi  x1, x0, 59   # skipped
        lbu   x5, 67(x8)
        sb    x5, 225(x8)
        bge   x7, x4, L2
        lw    x3, 208(x8)
        lh    x6, 86(x8)
L2:
        sw    x4, 40(x8)
        sll   x4, x5, x5
        sra   x6, x6, x3
        sh    x4, 206(x8)
        slt   x1, x2, x5
        add   x1, x1, x6
        lb    x3, 180(x8)
        xor   x5, x4, x5
        lbu   x6, 153(x8)
        slli  x3, x5, 20
        sltiu x4, x5, -745
        xori  x5, x7, 702
        lhu   x1, 234(x8)
        sw    x1, 172(x8)
        sw    x7, 176(x8)
        bne   x1, x2, L3
        add   x7, x3, x6
        or    x7, x5, x4
L3:
        bne   x2, x1, L4
        sll   x5, x7, x7
L4:
        slti  x3, x1, 819
        bne   x2, x5, L5
        bltu  x1, x2, L6
L5:
L6:
        sb    x5, 59(x8)
        sw    x1, 140(x8)
        sb    x1, 189(x8)
        bne   x4, x3, L7
        sh    x4, 130(x8)
        xori  x5, x1, 992
L7:
        sw    x3, 16(x8)
        sb    x2, 128(x8)
        lh    x2, 6(x8)
        sw    x2, 4(x8)
        slti  x2, x6, 1525
        add   x4, x3, x7
        or    x2, x2, x3
        sltu  x3, x2, x1
        auipc x9, 0
        jalr  x6, 20(x9)
        addi  x2, x0, 4   # skipped
        addi  x1, x0, 85   # skipped
        addi  x6, x0, 75   # skipped
        or    x1, x2, x6
        addi  x6, x7, -1648
        andi  x5, x7, -2005
        lw    x2, 68(x8)
        lb    x1, 21(x8)
        sb    x2, 150(x8)
        lb    x6, 225(x8)
        add   x7, x1, x6
        or    x1, x3, x1
        and   x5, x2, x6
        sh    x2, 22(x8)
        lb    x4, 242(x8)
        sb    x1, 155(x8)
        andi  x6, x6, 903
        sb    x4, 56(x8)
        bne   x3, x1, L8
L8:
        srl   x5, x7, x5
        auipc x9, 0
        jalr  x1, 20(x9)
        addi  x2, x0, 90   # skipped
        addi  x2, x0, 73   # skipped
        addi  x2, x0, 99   # skipped
        sltu  x4, x1, x4
        andi  x4, x4, -1944
        bne   x2, x1, L9
L9:
        jal   x1, L10
        andi  x7, x6, -1905
        and   x7, x6, x5
L10:
        srli  x7, x7, 14
        auipc x9, 0
        jalr  x3, 20(x9)
        addi  x2, x0, 7   # skipped
        addi  x3, x0, 78   # skipped
        addi  x3, x0, 90   # skipped
        sltu  x1, x1, x1
        and   x4, x7, x1
        andi  x1, x3, 1776
        auipc x9, 0
        jalr  x5, 20(x9)
        addi  x2, x0, 75   # skipped
        addi  x3, x0, 93   # skipped
        addi  x1, x0, 3   # skipped
        slt   x1, x7, x1
        addi  x5, x1, 683
        sltiu x4, x3, -406
        slt   x7, x1, x2
        jal   x2, L11
        or    x6, x5, x7
L11:
        slli  x7, x3, 1
        sh    x2, 140(x8)
        sra   x1, x6, x7
        lw    x1, 216(x8)
        or    x7, x3, x3
        ori   x1, x3, 1906
        srai  x5, x6, 12
        lbu   x1, 36(x8)
        lui   x7, 636484
        lhu   x7, 176(x8)
        lbu   x2, 192(x8)
        slt   x3, x1, x7
        srai  x7, x6, 15
        lh    x7, 108(x8)
        lw    x7, 108(x8)
        lh    x5, 152(x8)
        addi  x1, x1, 1633
        sltu  x1, x7, x4
        beq   x3, x7, L12
        jal   x2, L13
L13:
        lh    x7, 164(x8)
L12:
        blt   x5, x7, L14
        addi  x3, x7, 576
        addi  x3, x2, -1140
        sltu  x5, x7, x5
L14:
        addi  x3, x5, -1447
        srl   x3, x4, x4
        bne   x3, x1, L15
        auipc x9, 0
        jalr  x5, 12(x9)
        addi  x2, x0, 52   # skipped
        or    x7, x2, x6
        or    x1, x1, x5
L15:
        sub   x3, x2, x6
        and   x3, x1, x1
        slt   x1, x6, x4
        add   x3, x5, x1
        sltu  x6, x6, x5
        sh    x1, 120(x8)
        slt   x2, x4, x2
        lh    x7, 146(x8)
        addi  x5, x4, -1293
        auipc x9, 0
        jalr  x5, 16(x9)
        addi  x3, x0, 12   # skipped
        addi  x7, x0, 16   # skipped
        or    x2, x3, x5
        slti  x2, x4, -1070
        lb    x6, 90(x8)
        sw    x1, 236(x8)
        bge   x2, x4, L16
        addi  x6, x2, -1728
        sub   x2, x2, x6
        lhu   x7, 220(x8)
L16:
        blt   x2, x6, L17
        sltiu x5, x7, 1137
        jal   x2, L18
L17:
        auipc x5, 952102
        jal   x1, L19
L18:
        sw    x7, 52(x8)
L19:
        slti  x5, x7, 1420
        or    x4, x6, x1
        halt
