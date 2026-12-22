
class reg_sequence extends uvm_sequence #(reg_transaction);

    // [Recommended] Registers with the factory using uvm_object_utils,
    // not uvm_component_utils, since a sequence is a uvm_object, not a uvm_component
    `uvm_object_utils(reg_sequence)

    //no parent, obj not component
    function new(string name = "reg_sequence");
        super.new(name);
    endfunction

    virtual task pre_body();
        uvm_phase starting_phase = get_starting_phase();
        if (starting_phase != null)
            starting_phase.raise_objection(this);
    endtask

    virtual task body();
        repeat (5) begin
            req = reg_transaction::type_id::create("req");
            start_item(req); //start block

            //assert(req.randomize() with { wr_en == 1; });
            //this is a thing u can do

            //rand here, after start item, the reason doesnt really make sense to me :)
            if (!req.randomize()) `uvm_error(get_type_name(), "Randomization failed")
            finish_item(req); //hand off to dut
        end
    endtask

    virtual task post_body();
        uvm_phase starting_phase = get_starting_phase();
        if (starting_phase != null)
            starting_phase.drop_objection(this);
    endtask
endclass

`ifdef DONT_DEF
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
`endif