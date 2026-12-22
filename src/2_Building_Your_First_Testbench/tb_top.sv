module tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    bit clk; //inits to zero
    always #10 clk = ~clk;

    reg_if reg_if0 (clk);
    reg_block dut0 (reg_if0);

    initial begin
        //configure handle
        uvm_config_db #(virtual reg_if)::set(null, "uvm_test_top.*", "vif", reg_if0);
        run_test("reg_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule