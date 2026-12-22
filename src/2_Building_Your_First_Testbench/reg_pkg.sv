

// reg_if.sv     - interface reg_if
// reg_block.sv  - module reg_block (the DUT)
// reg_pkg.sv    - package reg_pkg: every class from section 2 to 11
// tb_top.sv     - module tb_top

package reg_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "2_Building_Your_First_Testbench/reg_transaction.svh"
    `include "2_Building_Your_First_Testbench/reg_driver.svh"
    `include "2_Building_Your_First_Testbench/reg_monitor.svh"
    `include "2_Building_Your_First_Testbench/reg_coverage.svh"
    `include "2_Building_Your_First_Testbench/reg_sequencer.svh"
    `include "2_Building_Your_First_Testbench/reg_sequence.svh"
    `include "2_Building_Your_First_Testbench/reg_agent.svh"
    `include "2_Building_Your_First_Testbench/reg_scoreboard.svh"
    `include "2_Building_Your_First_Testbench/reg_env.svh"
    `include "2_Building_Your_First_Testbench/reg_test.svh"

endpackage