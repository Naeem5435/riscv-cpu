# Short program for the pipeline chart in the README (run by tb/trace_tb.sv).
# It needs forwarding from both stages, one load-use stall and one taken branch.
        addi x5, x0, 64
        addi x6, x0, 7
        sw   x6, 0(x5)         # x6 from EX/MEM, x5 from MEM/WB
        lw   x1, 0(x5)
        add  x2, x1, x1        # waits one cycle for the load
        sub  x3, x2, x1        # x2 from EX/MEM
        beq  x3, x1, done      # 7 == 7, taken
        addi x4, x0, 1         # flushed
        addi x4, x0, 2         # flushed
done:   addi x7, x3, 1
        halt
