# jal and jalr: link values, targets, bit 0 of the jalr target, nested calls
        li   x10, 0
        jal  x1, f1            # x1 = 8
        addi x10, x10, 1
        auipc x5, 0
        jalr x6, 20(x5)        # skip the next 3 instructions (auipc + 20)
        addi x10, x10, 100
        addi x10, x10, 100
        addi x10, x10, 100
        addi x10, x10, 2
        auipc x7, 0
        addi x7, x7, 17        # odd address: jalr must clear bit 0
        jalr x8, 0(x7)
        addi x10, x10, 200
        addi x10, x10, 4       # target of the odd jalr
        li   sp, 0x400
        call outer
        addi x10, x10, 8
        jal  x0, end
f1:     addi x11, x0, 77
        jalr x0, 0(x1)
outer:  addi sp, sp, -4
        sw   ra, 0(sp)
        call inner
        lw   ra, 0(sp)
        addi sp, sp, 4
        addi x12, x12, 1
        ret
inner:  addi x12, x0, 40
        ret
end:    halt
