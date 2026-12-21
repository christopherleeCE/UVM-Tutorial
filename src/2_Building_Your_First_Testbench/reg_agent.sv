

class reg_agent extends uvm_agent;

    `uvm_component_utils(reg_agent)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    reg_driver    m_driver;
    reg_monitor   m_monitor;
    reg_sequencer m_sequencer;
    reg_coverage  m_coverage;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //see active vs passive agents, lowkey self explanatory
        if (get_is_active()) begin
            m_sequencer = reg_sequencer::type_id::create("m_sequencer", this);
            m_driver    = reg_driver::type_id::create("m_driver", this);
        end

        // A monitor and coverage are useful whether the agent is active or passive
        m_monitor  = reg_monitor::type_id::create("m_monitor", this);
        m_coverage = reg_coverage::type_id::create("m_coverage", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        if (get_is_active())
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);

        m_monitor.mon_analysis_port.connect(m_coverage.analysis_export);
    endfunction

    /* < in test.sv >
    // Mark a specific agent instance as passive
    uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);

    // Mark a specific agent instance as active (the default, shown here for symmetry)
    uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_ACTIVE);
    */



endclass