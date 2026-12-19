
    class reg_transaction extends uvm_sequence_item;

    rand bit       wr_en;
    rand bit       rd_en;
    rand bit [3:0] addr;
    rand bit [7:0] wdata;
        bit [7:0] rdata; //deliberatorly non rand, driven by monitor

    // _c stands for constraint, id imagine
    constraint wr_xor_rd_c {
        wr_en != rd_en;
    }

    //example code for adding an idle transaction
    // rand bit idle;

    // constraint one_op_c {
    // (wr_en + rd_en + idle) == 1;
    // }
  

    //register in uvm factiory, AND we are telling the factory that all these fields are int's, so that it knows how to 
    //implement the rint, copy, and compare, UVM_ALL_ON just says that those three functions should all be imp'd
    `uvm_object_utils_begin(reg_transaction)
        `uvm_field_int(wr_en,  UVM_ALL_ON)
        `uvm_field_int(rd_en,  UVM_ALL_ON)
        `uvm_field_int(addr,   UVM_ALL_ON)
        `uvm_field_int(wdata,  UVM_ALL_ON)
        `uvm_field_int(rdata,  UVM_ALL_ON)
    `uvm_object_utils_end

    //defining constructor for factory to use, no parent cus its an object, not a compononet
    function new(string name = "reg_transaction");
        super.new(name);
    endfunction

    endclass