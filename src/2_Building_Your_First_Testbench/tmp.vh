`ifdef DONT_DEF

// An object derived from uvm_object by itself does not get
// registered with the UVM factory unless the macro is called
// within the class definition


class my_object extends uvm_object;

    // Register current object type with the factory
    `uvm_object_utils (my_object)

    // Implementation : Create an object of the new class type and return it
    virtual function uvm_object create(string name="my_object");
        my_object obj = new(name);
        return obj;
    endfunction

    // This static method is used to access via scope operator ::
    // without having to create an object of the class
    static function string type_name();
        return "my_object";
    endfunction

    virtual function string get_type_name();
        return type_name;
    endfunction

endclass

class my_component extends uvm_component;

    `uvm_component_utils(my_component)

    //parent is needed, unlike in a obj, cus sa component has a heirarchy, objects do not, they are floating
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass


class child_block extends uvm_component;

    `uvm_component_utils(child_block)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_full_name(), "child_block is alive", UVM_LOW)
    endfunction

endclass

//this is a parent not in a inheretence sense of OOP, but in a heirarcy sense, like how
//cpu is the parent of the regfile, alu, instr_reg, etc, we do cpu.alu, cpu is parent, alu is child
class parent_block extends uvm_component;

    `uvm_component_utils(parent_block)

    child_block c1;

    //parent here is n ot uvm_comonet, it could be agent or top, or whatever creates it
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    //the create() block defines the child parent relationship, this is parent, "c1" is the child name
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        //run child create in build phase, not parent(this) constructor, why? cus the order of the creation, if we dont the factory fucks up?
        c1 = child_block::type_id::create("c1", this);
    endfunction

endclass


// ***these are some of the inbuilt functions for navigating the heirarchy***

// Get handle to parent uvm component that instantiated current component
extern virtual function uvm_component get_parent ();

// Get full hierarchical name of the current component
extern virtual function string get_full_name ();

// Get queue of all children instantiated under current component, not nested
extern function void get_children(ref uvm_component children[$]);

// Get handle to a child by the given name
extern function uvm_component get_child (string name);

// Used in an iterable to get the next child component handle
extern function int get_next_child (ref string name);

// Get the first child handle under current component
extern function int get_first_child (ref string name);

// Get total number of child components, not nested
extern function int get_num_children ();

// Returns 1 if there is atleast one component instantiated
extern function int has_child (string name);

// Get nested child component handle by hierarchical path
extern function uvm_component lookup (string name);

// Depth of the current component from uvm_top=0, uvm_test=1, etc
extern function int unsigned get_depth();



// ***here is some example usage of them***

class apb_monitor extends uvm_component;

class apb_agent extends uvm_component;
	apb_monitor	 	m_apb_monitor;
endclass

class child_comp extends uvm_component;

class top_comp extends uvm_component;

	// Child component instantiations
	child_comp 		m_child_comp_sa [5];
	apb_agent 		m_apb_agent;


  	virtual function void end_of_elaboration_phase(uvm_phase phase);

		// Local variables to hold temporary results
    	uvm_component 	l_comp_h;
    	uvm_component 	l_comp_q [$];

		// Get parent and print it
    	l_comp_h = get_parent();
    	`uvm_info ("tag", $sformatf("get_parent=%s", l_comp_h.get_name()), UVM_LOW)

		// Get all children and print them
    	get_children(l_comp_q);
    	foreach (l_comp_q[i])
      		`uvm_info ("tag", $sformatf("child_%0d = %s", i, l_comp_q[i].get_name()), UVM_LOW)

    	// Get a specific child component and print name
    	l_comp_h = get_child("m_child_comp_2");
    	`uvm_info ("tag", $sformatf("Found %s", l_comp_h.get_name()), UVM_LOW)

		// Other function calls
    	`uvm_info ("tag", $sformatf("number of children = %0d", get_num_children()), UVM_LOW)
	    `uvm_info ("tag", $sformatf("has_child('abc') = %0d", has_child("abc")), UVM_LOW)
    	`uvm_info ("tag", $sformatf("has_child('m_apb_agent') = %0d", has_child("m_apb_agent")), UVM_LOW)
    	`uvm_info ("tag", $sformatf("get_depth = %0d", get_depth()), UVM_LOW)

		// Lookup failure will result in a warning
    	l_comp_h = lookup("m_apb_monitor");
    	if (l_comp_h)
      		`uvm_info ("tag", $sformatf("Found %s", l_comp_h.get_full_name()), UVM_LOW)

		// Lookup requires full hierarchical path to the component
      	l_comp_h = lookup("m_apb_agent.m_apb_monitor");
    	if (l_comp_h)
      		`uvm_info ("tag", $sformatf("Found %s", l_comp_h.get_full_name()), UVM_LOW)

  	endfunction
endclass

//control nobs for the monitor
bit enable_check    = 1;
bit enable_coverage = 1;

virtual task run_phase(uvm_phase phase);
    ...
    if (enable_check)
        check_protocol(tr);

    if (enable_coverage)
        cg_trans.sample();
    ...
endtask

//does the same thing (no ifs tho)
uvm_config_db #(bit)::set(this, "*.agt0.monitor", "enable_check", 0);
uvm_config_db #(bit)::set(this, "*.agt0.monitor", "enable_coverage", 0);

virtual class uvm_subscriber #(type T=int) extends uvm_component;
    typedef uvm_subscriber #(T) this_type;

    uvm_analysis_imp #(T, this_type) analysis_export;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_export = new("analysis_imp", this);
    endfunction

    //not imp'd by design, this is required to be imp'd by the derived classes
    pure virtual function void write(T t);
endclass


//agent stuff?????
virtual function void build_phase(uvm_phase phase);
  super.build_phase(phase);

  m_sequencer = uvm_sequencer#(reg_transaction)::type_id::create("m_sequencer", this);
  m_driver    = reg_driver::type_id::create("m_driver", this);
endfunction

virtual function void connect_phase(uvm_phase phase);
  super.connect_phase(phase);

  // Connect the driver's seq_item_port to the sequencer's seq_item_export
  m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
endfunction


//preventing this sim from ending early
//this is in test.sv
task run_phase(uvm_phase phase);
  reg_sequence seq;
  seq = reg_sequence::type_id::create("seq");

  phase.raise_objection(this);
  seq.start(m_sequencer);
  phase.drop_objection(this);
endtask

//A default sequence is a sequence you tell UVM to start automatically on a sequencer at the beginning of a given phase, so no test code has to call start().
//here prebody and post body is needed
class reg_sequence extends uvm_sequence #(reg_transaction);

  `uvm_object_utils(reg_sequence)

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
      start_item(req);
      assert(req.randomize());
      finish_item(req);
    end
  endtask

  virtual task post_body();
    uvm_phase starting_phase = get_starting_phase();
    if (starting_phase != null)
      starting_phase.drop_objection(this);
  endtask

endclass

//in evn.sv, this connects the scoreboard to the monitor (who is in an agent)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        m_agent.m_monitor.mon_analysis_port.connect(m_scoreboard.ap_imp);
    endfunction
`endif