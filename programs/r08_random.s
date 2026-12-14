# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, 0
        li   x2, 1
        li   x3, -2147483648
        li   x4, -2147483648
        li   x5, 1104141102
        li   x6, -2147483648
        li   x7, 1
        sll   x5, x2, x4
        add   x4, x2, x2
        lbu   x3, 23(x8)
        srli  x1, x7, 3
        beq   x6, x6, L0
        sw    x1, 60(x8)
        bltu  x1, x1, L1
L0:
        blt   x4, x3, L2
        lh    x7, 26(x8)
L1:
L2:
        bge   x2, x5, L3
        sw    x1, 204(x8)
        addi  x1, x6, -1646
L3:
        sltiu x2, x4, -847
        and   x6, x3, x5
        sub   x2, x2, x4
        andi  x4, x7, -1790
        slti  x7, x1, -1594
        andi  x2, x5, 376
        sw    x1, 228(x8)
        slti  x6, x4, -2032
        sh    x1, 80(x8)
        add   x6, x1, x6
        sltiu x6, x3, -358
        slt   x1, x1, x4
        lbu   x3, 90(x8)
        addi  x1, x1, -1369
        and   x4, x3, x3
        andi  x7, x3, -1647
        srl   x1, x0, x4
        slli  x7, x2, 31
        slli  x3, x6, 4
        lhu   x5, 202(x8)
        bge   x2, x5, L4
        addi  x2, x6, -233
        sra   x0, x2, x1
        sb    x4, 75(x8)
L4:
        sb    x5, 234(x8)
        sub   x2, x4, x2
        srl   x2, x5, x6
        sw    x7, 168(x8)
        srli  x1, x7, 29
        lb    x5, 100(x8)
        sh    x3, 88(x8)
        andi  x1, x7, 1933
        lb    x1, 195(x8)
        addi  x5, x2, -448
        sw    x7, 28(x8)
        or    x3, x3, x7
        or    x5, x2, x6
        sh    x1, 168(x8)
        sra   x5, x1, x4
        xori  x1, x2, -771
        andi  x5, x1, 825
        srai  x7, x6, 15
        slt   x3, x4, x2
        and   x7, x7, x7
        sub   x1, x5, x7
        xori  x3, x7, -2046
        lhu   x4, 82(x8)
        xor   x6, x6, x6
        ori   x4, x7, 1407
        sra   x3, x1, x2
        slti  x3, x7, 456
        jal   x4, L5
L5:
        andi  x6, x2, 89
        srli  x3, x4, 0
        sb    x4, 164(x8)
        and   x4, x4, x0
        jal   x2, L6
        add   x4, x5, x2
        blt   x7, x7, L7
L6:
        sll   x5, x7, x6
L7:
        lb    x4, 91(x8)
        srli  x2, x1, 5
        and   x1, x4, x4
        bge   x3, x5, L8
L8:
        auipc x7, 256644
        sw    x2, 248(x8)
        andi  x3, x4, 1643
        srai  x3, x4, 18
        sra   x3, x1, x6
        add   x1, x6, x6
        slti  x2, x1, -345
        jal   x5, L9
        srli  x6, x7, 1
        auipc x7, 984246
L9:
        lh    x1, 190(x8)
        slli  x6, x1, 2
        sh    x5, 134(x8)
        sll   x2, x7, x2
        srai  x3, x4, 27
        sltu  x2, x1, x1
        andi  x6, x4, 2029
        andi  x3, x1, -1133
        srai  x7, x2, 29
        sra   x6, x2, x3
        bge   x2, x3, L10
L10:
        srl   x2, x4, x4
        lui   x5, 599053
        auipc x4, 299451
        bne   x5, x4, L11
        sltu  x4, x1, x2
L11:
        bge   x7, x4, L12
        lb    x2, 220(x8)
        or    x3, x7, x7
        xor   x3, x1, x3
L12:
        add   x1, x7, x2
        sub   x6, x6, x7
        slt   x3, x6, x3
        sb    x1, 58(x8)
        xori  x5, x6, 1447
        lbu   x2, 121(x8)
        andi  x0, x6, -586
        xor   x6, x6, x1
        lhu   x3, 104(x8)
        lbu   x3, 203(x8)
        lui   x1, 839472
        add   x1, x6, x3
        lbu   x6, 0(x8)
        lh    x4, 178(x8)
        sltiu x7, x2, 1951
        auipc x6, 329768
        sra   x2, x7, x2
        slli  x6, x7, 7
        bltu  x6, x7, L13
L13:
        lh    x1, 174(x8)
        slli  x5, x7, 16
        bltu  x3, x4, L14
L14:
        srl   x6, x4, x4
        or    x6, x3, x5
        sh    x6, 178(x8)
        sw    x1, 220(x8)
        sra   x3, x4, x4
        bge   x2, x4, L15
        slti  x2, x4, -1362
L15:
        lbu   x3, 128(x8)
        lb    x6, 182(x8)
        xori  x6, x4, -2030
        lbu   x4, 135(x8)
        sra   x7, x4, x1
        bltu  x1, x5, L16
        or    x6, x2, x2
L16:
        jal   x5, L17
L17:
        sltu  x1, x3, x3
        bltu  x7, x3, L18
        beq   x7, x3, L19
L19:
        and   x7, x4, x5
L18:
        jal   x7, L20
L20:
        sra   x1, x4, x7
        andi  x1, x4, -569
        halt
