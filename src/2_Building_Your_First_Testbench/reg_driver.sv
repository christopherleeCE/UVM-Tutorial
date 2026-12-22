class reg_driver extends uvm_driver #(reg_transaction);

    `uvm_component_utils(reg_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    //virtual handle (a refrence to a real handle in top (the interface))
    //starts as null, points to nothing
    virtual reg_if vif;

    virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

        //look up a virtual reg_if stored under the name "vif" that is visible
        //from this component's scope; on success, deep copy the handle into vif
        //find reg_if obj of path this "" and name "vif" and atach, if found attach it to reg_if
        if (!uvm_config_db #(virtual reg_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface reg_if")

        /*
        That just leaves one question: where does reg_driver's scope string, "uvm_test_top.m_top_env.m_agent.m_driver",
        actually come from? It's nothing more than reg_driver's own full name in the component hierarchy
        - get(this, "", "vif", vif) passes this and an empty string, which together mean "use exactly my own position,
        nothing more." That position is built up piece by piece, one level per component:

        set(null, "uvm_test_top.*", "vif", reg_if0);  // post reg_if0 as "vif" for anything under uvm_test_top
        get(this, "", "vif", vif);                    // is there a "vif" for me? if so, put it in vif
        */

        end//after this vif is a refrence to a handle from the top so it can ac actually touch signals
    endfunction

    virtual task run_phase(uvm_phase phase);
        reg_transaction tr;

        forever begin
            // 1. Get next item from the sequencer
            seq_item_port.get_next_item(tr); //Q: is seq_item_port a reserved keywork do we have to define this ourselves or is is a default feild in the driver class

            // 2. Drive request signals, then wait for the DUT to act on them
            @(posedge vif.clk); //this is just alligning the clk edge
            vif.wr_en <= tr.wr_en;
            vif.rd_en <= tr.rd_en;
            vif.addr  <= tr.addr;
            vif.wdata <= tr.wdata;
            @(posedge vif.clk); //on this clk edge ports are driven with stimulus

            // Clear the request now that the DUT has sampled it once, so it is not repeated
            vif.wr_en <= 0;
            vif.rd_en <= 0;

            // 3. For a read, rdata isn't valid until one cycle later
            //if it was a read, wait a clk, just like how in SVA asserts are done on negedge, we are waitng a clk
            if (tr.rd_en) begin
                @(posedge vif.clk);
                tr.rdata = vif.rdata;
            end

            // 4. Tell the sequencer this item is done
            seq_item_port.item_done();
        end
    endtask



endclass