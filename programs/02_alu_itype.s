# All I-type ALU instructions, including negative immediates whose bit 30 is set
        li    x1, 100
        li    x2, -100
        addi  x3, x1, -1024    # inst[30] = 1: must stay an add, not a sub
        addi  x4, x1, 2047
        addi  x5, x2, -2048
        slti  x6, x2, -99
        slti  x7, x1, -1
        sltiu x8, x1, -1       # -1 is the largest unsigned value
        sltiu x9, x2, 5
        xori  x10, x1, -1      # not
        xori  x11, x2, 0x555
        ori   x12, x1, -1024
        andi  x13, x2, 0x7F0
        andi  x14, x2, -16
        slli  x15, x1, 20
        srli  x16, x2, 4
        srai  x17, x2, 4
        srai  x18, x2, 31
        srli  x19, x2, 31
        slli  x20, x2, 0
        addi  x0, x1, 5        # writes to x0 are ignored
        add   x21, x0, x0
        halt
