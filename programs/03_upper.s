# lui and auipc
        lui   x1, 0x12345
        lui   x2, 0xFFFFF
        lui   x3, 0
        auipc x4, 0            # pc = 12
        auipc x5, 1
        auipc x6, 0xFFFFF      # pc - 4096
        lui   x7, 0x80000
        addi  x7, x7, -1
        halt
