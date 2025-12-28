class env_config extends uvm_object;
    `uvm_object_utils(env_config)
    
    agent_config cfg[];
    int no_of_agts = 2;
    bit is_active = UVM_ACTIVE;
   uart_reg_block regmodel; 
    function new(string name="env_config");
        super.new(name);
    endfunction
endclass
