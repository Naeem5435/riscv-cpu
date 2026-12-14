# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, 0
        li   x2, 1322
        li   x3, 1
        li   x4, -1
        li   x5, 2147483647
        li   x6, 0
        li   x7, 0
        slti  x4, x6, -720
        ori   x6, x3, -305
        sra   x2, x1, x3
        lb    x4, 156(x8)
        bne   x2, x2, L0
        jal   x7, L1
L0:
        sw    x6, 12(x8)
        sh    x7, 112(x8)
L1:
        addi  x5, x5, 269
        sb    x5, 146(x8)
        addi  x5, x6, 1050
        or    x6, x4, x4
        auipc x9, 0
        jalr  x4, 16(x9)
        addi  x7, x0, 31   # skipped
        addi  x6, x0, 57   # skipped
        xor   x5, x5, x5
        and   x7, x3, x7
        addi  x5, x4, -39
        or    x5, x1, x5
        sb    x2, 230(x8)
        bgeu  x6, x3, L2
L2:
        lhu   x6, 196(x8)
        xor   x7, x4, x6
        ori   x2, x6, 954
        slt   x2, x6, x6
        xori  x5, x6, -1767
        lb    x1, 43(x8)
        srai  x4, x4, 8
        sh    x7, 74(x8)
        srli  x7, x5, 3
        ori   x1, x3, 725
        sltu  x1, x6, x6
        slti  x4, x5, -1198
        addi  x1, x1, -1737
        lw    x3, 176(x8)
        sh    x5, 46(x8)
        sh    x2, 88(x8)
        jal   x1, L3
        sw    x2, 140(x8)
L3:
        bge   x2, x4, L4
        sra   x2, x3, x5
L4:
        slt   x5, x7, x6
        lui   x6, 892724
        bgeu  x2, x7, L5
        ori   x6, x1, -1914
        sub   x5, x2, x3
        or    x4, x6, x4
L5:
        lh    x1, 32(x8)
        sltu  x4, x3, x5
        slli  x4, x3, 11
        lh    x7, 222(x8)
        lb    x6, 169(x8)
        add   x3, x7, x5
        sra   x3, x5, x3
        and   x3, x3, x5
        lh    x1, 162(x8)
        lui   x1, 548476
        sh    x5, 40(x8)
        xor   x3, x4, x0
        lh    x4, 22(x8)
        sll   x1, x5, x7
        and   x3, x7, x4
        beq   x4, x5, L6
        and   x6, x5, x4
        sltiu x3, x0, -113
        sub   x4, x1, x4
L6:
        sw    x7, 4(x8)
        and   x7, x2, x1
        add   x2, x3, x2
        sra   x7, x1, x3
        blt   x4, x2, L7
L7:
        sub   x1, x5, x3
        lbu   x7, 203(x8)
        sltu  x3, x7, x3
        sh    x7, 98(x8)
        lb    x3, 211(x8)
        srli  x7, x3, 3
        and   x7, x1, x4
        xori  x1, x3, 1713
        addi  x4, x4, -1717
        lhu   x5, 254(x8)
        sw    x4, 172(x8)
        xori  x6, x1, 835
        andi  x1, x5, 558
        sub   x5, x7, x2
        lb    x7, 84(x8)
        lw    x3, 16(x8)
        or    x3, x1, x4
        lbu   x4, 107(x8)
        slli  x1, x2, 24
        add   x3, x2, x6
        bge   x7, x7, L8
        srai  x3, x2, 23
        sltiu x2, x2, 726
        sw    x3, 224(x8)
L8:
        xor   x6, x5, x3
        sw    x7, 40(x8)
        srai  x3, x5, 27
        lw    x4, 216(x8)
        andi  x3, x7, 725
        andi  x7, x7, 758
        sltu  x7, x5, x4
        srl   x4, x3, x4
        beq   x2, x3, L9
        addi  x3, x7, -1841
L9:
        sh    x1, 56(x8)
        sra   x6, x4, x7
        beq   x1, x1, L10
L10:
        lb    x4, 240(x8)
        sltu  x1, x4, x1
        lb    x3, 47(x8)
        sw    x6, 148(x8)
        add   x3, x5, x2
        xor   x4, x5, x3
        srl   x5, x4, x2
        sw    x1, 96(x8)
        lw    x7, 184(x8)
        sb    x7, 31(x8)
        slti  x2, x4, -1605
        xori  x2, x7, -476
        srai  x5, x2, 1
        xor   x2, x7, x7
        or    x1, x5, x6
        add   x4, x6, x7
        sb    x4, 91(x8)
        slli  x7, x6, 2
        slti  x6, x3, -323
        lb    x0, 55(x8)
        sra   x7, x7, x1
        and   x4, x4, x7
        srai  x3, x2, 18
        bltu  x3, x3, L11
        and   x6, x1, x1
L11:
        xori  x1, x3, -1159
        sub   x3, x4, x3
        sltiu x6, x1, 1764
        bgeu  x5, x2, L12
L12:
        sw    x6, 176(x8)
        sh    x4, 144(x8)
        sub   x1, x3, x4
        lh    x6, 6(x8)
        xor   x7, x5, x3
        sll   x1, x1, x1
        addi  x6, x7, 1970
        or    x5, x3, x3
        add   x4, x6, x7
        jal   x2, L13
        sub   x5, x3, x7
        sb    x1, 7(x8)
L13:
        srai  x6, x2, 14
        lhu   x4, 162(x8)
        slti  x5, x4, -1132
        halt
