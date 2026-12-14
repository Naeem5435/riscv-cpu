# All R-type ALU instructions, with signed and unsigned edge values
        li   x1, 0x7FFFFFFF
        li   x2, 0x80000000
        li   x3, -5
        li   x4, 3
        li   x5, 31
        add  x6, x1, x4        # signed overflow wraps
        sub  x7, x2, x4
        sub  x8, x4, x3
        sll  x9, x4, x5        # shift by 31
        sll  x10, x3, x4
        slt  x11, x3, x4       # -5 < 3 signed
        slt  x12, x4, x3
        sltu x13, x3, x4       # 0xFFFFFFFB < 3 unsigned? no
        sltu x14, x4, x3
        xor  x15, x1, x3
        srl  x16, x3, x4
        srl  x17, x2, x5
        sra  x18, x3, x4
        sra  x19, x2, x5
        or   x20, x3, x4
        and  x21, x3, x1
        li   x22, 33           # shifts only use the low 5 bits
        sll  x23, x4, x22
        sra  x24, x2, x22
        slt  x25, x2, x1       # most negative < most positive
        sltu x26, x2, x1
        add  x27, x0, x0
        sub  x28, x0, x4
        halt
