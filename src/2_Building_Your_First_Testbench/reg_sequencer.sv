
//nothing really needed
class reg_sequencer extends uvm_sequencer #(reg_transaction);

    `uvm_component_utils(reg_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass

//some example code
`ifndef DONT_DEF
class reg_limited_sequence extends uvm_sequence #(reg_transaction);

    `uvm_object_utils(reg_limited_sequence)

    //declares p_sequancer, which is attached to m_sequencer, a field in the uvm_sequence
    //both are bound to the sequencer that created them
    /*
    Both handles point to the same sequencer object. m_sequencer always exists and works on
    any sequencer; p_sequencer only exists when the macro is used, and the cast fails with
    a fatal error if the sequence is started on a sequencer of a different type

    The name is unfortunate in one way: this article's m_sequencer is just a variable name for the sequencer
    instance inside the environment, unrelated to the m_sequencer handle that every sequence carries.
    */
    `uvm_declare_p_sequencer(reg_sequencer) 


    function new(string name = "reg_limited_sequence");
        super.new(name);
    endfunction

    //this would go into tests build phase
    //uvm_config_db #(uvm_object_wrapper)::set(this, ".run_phase", "default_sequence", reg_sequence::type_id::get());

    /*
    virtual task pre_body();
        uvm_phase starting_phase = get_starting_phase();
        if (starting_phase != null) //check if we even need this
            starting_phase.raise_objection(this);
    endtask
    */

    virtual task body();
        // max_transactions only exists in reg_sequencer, so p_sequencer is needed
        repeat(p_sequencer.max_transactions) begin
        req = reg_transaction::type_id::create("req");
        start_item(req);
        if (!req.randomize()) `uvm_error("SEQ", "Randomization failed")
            finish_item(req);
        end
    endtask

    /*
    virtual task post_body();
        uvm_phase starting_phase = get_starting_phase(); //check if we even need ths
        if (starting_phase != null)
            starting_phase.drop_objection(this);
    endtask
    */

endclass
`endif