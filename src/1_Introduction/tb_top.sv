
import uvm_pkg::*;
`include "uvm_macros.svh"

//order matters, just like in C and SV, it needs to be declared first before it is used when single file
class my_env extends uvm_env;

    //heavvy comments in next class, give more context to structur here

    //register
	`uvm_component_utils(my_env)

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction : new

	function void build_phase (uvm_phase phase);
		super.build_phase (phase);
	endfunction : build_phase

    //declare run phase of env, all we have this do is define a UVM_INFO stamp
	task run_phase (uvm_phase phase);
		`uvm_info(get_name(), $sformatf ("Hello UVM! Simulation has started. exit code 0xD5"), UVM_LOW)
	endtask : run_phase

endclass : my_env

class base_test extends uvm_test;

    //register our class with factory since it is a uvm_component
    //and does some overrides for funct
    `uvm_component_utils(base_test)

    //declare a handle to our env
    my_env m_top_env;

    /*
    Constructor (via the factory)
    create() → factory → new(). This makes the object exist and registers its name and
    parent in the hierarchy. The object is there, but it's an empty shell with no children yet.
    */

    //defining our constructor, invoked by using new(), the name of our constructor
    function new(string name, uvm_component parent = null);
        super.new(name, parent); //our constructor is just the parent constructor
    endfunction : new

    //UVM calls build phase on each component, and the build phase, which builds out the components
    //in building out the component, the child create()/new() will get called, creating the children
    //those children then will run there own build phase

    //defining our build phase, here it calls the factory with create(), create() -> factory -> new() (the one we just defined above)
    //virtual enable polymorphoism
    virtual function void build_phase (uvm_phase phase);

        //calling parent build phase, letting parent do its setup first
        super.build_phase (phase);

        //the parent of this create call is "base_test"
        m_top_env = my_env::type_id::create("m_top_env", this);

    endfunction : build_phase

    //defining eoe phase
    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

endclass

//this will actulaly call the code above
module tb_top;

  initial begin
    run_test("base_test");
  end

endmodule