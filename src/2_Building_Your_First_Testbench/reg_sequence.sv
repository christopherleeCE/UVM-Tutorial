
class reg_sequence extends uvm_sequence #(reg_transaction);

    // [Recommended] Registers with the factory using uvm_object_utils,
    // not uvm_component_utils, since a sequence is a uvm_object, not a uvm_component
    `uvm_object_utils(reg_sequence)

    //no parent, obj not component
    function new(string name = "reg_sequence");
        super.new(name);
    endfunction

    virtual task body();
        repeat (5) begin
            req = reg_transaction::type_id::create("req");
            start_item(req); //start block

            //assert(req.randomize() with { wr_en == 1; });
            //this is a thing u can do

            //rand here, after start item, the reason doesnt really make sense to me :)
            assert(req.randomize());
            finish_item(req); //hand off to dut
        end
    endtask
endclass

class reg_write_only_sequence extends reg_sequence;

    `uvm_object_utils(reg_write_only_sequence)

    function new(string name = "reg_write_only_sequence");
        super.new(name);
    endfunction

    //override body function
    virtual task body();
        repeat (5) begin
        req = reg_transaction::type_id::create("req");
        start_item(req);
        assert(req.randomize() with { wr_en == 1; });
        finish_item(req);
        end
    endtask

endclass