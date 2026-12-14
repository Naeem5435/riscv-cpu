# Every load and store width at every legal offset
        li   x1, 0x80FF7F01
        li   x2, 0x40
        sw   x1, 0(x2)
        lb   x3, 0(x2)
        lb   x4, 1(x2)
        lb   x5, 2(x2)
        lb   x6, 3(x2)
        lbu  x7, 2(x2)
        lbu  x8, 3(x2)
        lh   x9, 0(x2)
        lh   x10, 2(x2)
        lhu  x11, 2(x2)
        lw   x12, 0(x2)
        li   x13, 0xA1B2C3D4
        sb   x13, 4(x2)
        sb   x13, 5(x2)
        sb   x13, 6(x2)
        sb   x13, 7(x2)
        lw   x14, 4(x2)
        sh   x13, 8(x2)
        sh   x13, 10(x2)
        lw   x15, 8(x2)
        sw   x13, 12(x2)
        sb   x0, 13(x2)        # clear one byte only
        lw   x16, 12(x2)
        sh   x0, 14(x2)        # clear one half only
        lw   x17, 12(x2)
        addi x18, x2, 16
        sw   x1, -4(x18)       # negative offset
        lw   x19, -4(x18)
        sw   x1, 0x7FC(x0)     # top of the low 2 KB
        lw   x20, 0x7FC(x0)
        lw   x21, 0x100(x0)    # untouched memory reads 0
        halt
