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

    /*
    run_test("reg_test") instantiates reg_test, and UVM always names thetop-level test instance uvm_test_top, regardless of the class's actual name
    reg_test owns m_top_env, a reg_env
    reg_env owns m_agent, a reg_agent
    reg_agent owns m_driver, the actual reg_driver instance asking for vif
    */

endmodule