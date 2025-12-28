class agent_config extends uvm_object;
`uvm_object_utils(agent_config)
virtual uart_if vif;
function new(string name="agent_config");
super.new(name);
endfunction
bit is_active=UVM_ACTIVE;
endclass