
//in case you (me) are to dumb to read, this is a subscriber
class reg_coverage extends uvm_subscriber #(reg_transaction);

    `uvm_component_utils(reg_coverage)

    reg_transaction trans;

    covergroup cg_reg_transaction;
        coverpoint trans.addr;
        coverpoint trans.wr_en;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_reg_transaction = new();
    endfunction

    virtual function void write(reg_transaction t);
        trans = t;
        cg_reg_transaction.sample();
    endfunction

    //TODO NOT HERE
    // virtual function void connect_phase(uvm_phase phase);
    //     super.connect_phase(phase);
    //     m_monitor.mon_analysis_port.connect(m_coverage.analysis_export);
    // endfunction

endclass