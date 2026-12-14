`timescale 1ns/1ps
// Runs all eleven unit testbenches in one simulation and prints a summary.
module unit_tb;

  program_counter_tb  #(.STANDALONE(0)) t_pc   ();
  inst_mem_tb         #(.STANDALONE(0)) t_imem ();
  data_mem_tb         #(.STANDALONE(0)) t_dmem ();
  reg_file_tb         #(.STANDALONE(0)) t_rf   ();
  imm_gen_tb          #(.STANDALONE(0)) t_imm  ();
  alu_logic_tb        #(.STANDALONE(0)) t_alu  ();
  branch_comp_tb      #(.STANDALONE(0)) t_bc   ();
  control_unit_tb     #(.STANDALONE(0)) t_ctrl ();
  pipe_reg_tb         #(.STANDALONE(0)) t_preg ();
  fwd_logic_tb        #(.STANDALONE(0)) t_fwd  ();
  hazard_detection_tb #(.STANDALONE(0)) t_haz  ();

  int failed;

  initial begin
    wait (t_pc.done && t_imem.done && t_dmem.done && t_rf.done && t_imm.done && t_alu.done &&
          t_bc.done && t_ctrl.done && t_preg.done && t_fwd.done && t_haz.done);
    failed = (t_pc.errors   != 0) + (t_imem.errors != 0) + (t_dmem.errors != 0) +
             (t_rf.errors   != 0) + (t_imm.errors  != 0) + (t_alu.errors  != 0) +
             (t_bc.errors   != 0) + (t_ctrl.errors != 0) + (t_preg.errors != 0) +
             (t_fwd.errors  != 0) + (t_haz.errors  != 0);
    $display("--------------------------------------------");
    if (failed == 0) $display("ALL 11 UNIT TESTBENCHES PASSED");
    else             $display("%0d OF 11 UNIT TESTBENCHES FAILED", failed);
    $finish;
  end

endmodule
