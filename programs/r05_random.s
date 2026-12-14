# Random program from tools/gen_random.py. Do not edit by hand.
        li   x8, 0x100
        li   x1, -2147483648
        li   x2, -2695
        li   x3, 1703539058
        li   x4, 1
        li   x5, -327
        li   x6, 1
        li   x7, -1
        sll   x6, x3, x2
        lw    x3, 8(x8)
        slt   x3, x5, x2
        and   x5, x1, x2
        sltu  x2, x5, x4
        add   x5, x3, x4
        bge   x3, x6, L0
L0:
        sb    x7, 131(x8)
        sh    x2, 106(x8)
        or    x1, x7, x7
        sw    x3, 116(x8)
        sltu  x2, x4, x2
        andi  x4, x7, -1915
        sltiu x3, x3, 1360
        lbu   x1, 141(x8)
        andi  x7, x4, -126
        sltu  x1, x2, x2
        bge   x2, x6, L1
L1:
        sw    x5, 148(x8)
        sw    x0, 136(x8)
        sltu  x4, x2, x4
        blt   x6, x7, L2
        sb    x3, 132(x8)
L2:
        sltiu x1, x3, 338
        slt   x1, x7, x4
        srli  x1, x1, 19
        jal   x6, L3
        sll   x1, x4, x5
L3:
        sh    x5, 180(x8)
        sw    x3, 44(x8)
        sub   x5, x1, x6
        bltu  x3, x7, L4
        sra   x6, x3, x1
L4:
        lhu   x3, 0(x8)
        sw    x3, 8(x8)
        ori   x5, x2, 1399
        ori   x6, x6, 1004
        lw    x3, 188(x8)
        sw    x1, 236(x8)
        sltu  x6, x4, x3
        sb    x5, 243(x8)
        sb    x4, 154(x8)
        sw    x5, 116(x8)
        lb    x4, 192(x8)
        srai  x6, x5, 25
        slti  x6, x4, -1567
        auipc x7, 301107
        lui   x4, 475592
        lbu   x5, 251(x8)
        srli  x2, x6, 19
        sw    x6, 0(x8)
        xor   x7, x7, x6
        lhu   x0, 16(x8)
        sub   x6, x2, x6
        slli  x2, x3, 29
        srl   x1, x6, x2
        bgeu  x3, x7, L5
        sltu  x5, x1, x5
        sltiu x7, x2, 251
L5:
        beq   x7, x7, L6
        sw    x2, 100(x8)
L6:
        ori   x3, x2, -1957
        lhu   x1, 218(x8)
        bgeu  x1, x2, L7
        xori  x6, x4, 1185
        lw    x4, 164(x8)
        xor   x4, x7, x3
L7:
        xori  x2, x2, 1218
        bne   x4, x1, L8
        lhu   x5, 240(x8)
L8:
        or    x3, x4, x3
        jal   x3, L9
        xori  x1, x6, -1930
        sub   x7, x5, x3
L9:
        sra   x4, x5, x5
        auipc x7, 313205
        sra   x7, x6, x2
        lbu   x4, 183(x8)
        bne   x6, x1, L10
L10:
        auipc x9, 0
        jalr  x5, 12(x9)
        addi  x3, x0, 22   # skipped
        addi  x1, x6, -1114
        sltu  x3, x2, x3
        sra   x5, x2, x4
        or    x4, x1, x1
        bge   x5, x3, L11
        lw    x1, 16(x8)
        ori   x4, x5, 194
L11:
        sh    x2, 230(x8)
        andi  x1, x4, -76
        lb    x4, 168(x8)
        slt   x5, x3, x7
        jal   x1, L12
L12:
        sll   x1, x5, x4
        lb    x3, 25(x8)
        bltu  x7, x1, L13
        auipc x4, 496759
L13:
        lhu   x6, 130(x8)
        blt   x3, x7, L14
        xori  x4, x3, -470
        sra   x1, x3, x4
        ori   x2, x3, 1082
L14:
        lhu   x7, 106(x8)
        ori   x6, x4, 1656
        ori   x3, x4, -1289
        auipc x2, 500778
        sb    x4, 167(x8)
        sw    x2, 196(x8)
        lui   x1, 604615
        slli  x7, x5, 19
        sub   x4, x7, x7
        jal   x1, L15
L15:
        sb    x3, 241(x8)
        srl   x5, x4, x6
        sltu  x3, x1, x6
        slt   x2, x5, x2
        andi  x2, x6, 667
        slti  x4, x1, -1959
        sw    x4, 124(x8)
        sb    x3, 220(x8)
        auipc x6, 173407
        addi  x7, x3, -1735
        add   x5, x7, x1
        sltu  x1, x5, x5
        lui   x6, 884961
        sb    x4, 11(x8)
        jal   x7, L16
        andi  x1, x5, -1802
L16:
        lhu   x6, 82(x8)
        xori  x6, x3, -1500
        sh    x2, 116(x8)
        jal   x4, L17
        ori   x1, x7, 199
L17:
        sw    x6, 148(x8)
        auipc x9, 0
        jalr  x1, 12(x9)
        addi  x5, x0, 52   # skipped
        xor   x1, x6, x5
        xori  x3, x6, 12
        srai  x6, x3, 28
        sra   x3, x1, x7
        slt   x5, x6, x3
        beq   x5, x4, L18
        xori  x3, x4, 228
        or    x5, x7, x4
        andi  x1, x3, -1903
L18:
        slli  x7, x6, 4
        beq   x1, x7, L19
        sub   x7, x4, x1
L19:
        add   x5, x3, x5
        sub   x1, x4, x5
        lw    x1, 240(x8)
        slt   x4, x6, x3
        halt
