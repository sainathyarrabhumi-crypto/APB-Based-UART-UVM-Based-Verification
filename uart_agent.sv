class agent extends uvm_agent;
`uvm_component_utils(agent)
uart_drv drv;
uart_mon mon;
uart_seqr seqr;
virtual uart_if vif;
agent_config cfg;
function new(string name="agent",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db #(agent_config)::get(this,"","agt_cfg",cfg))
`uvm_fatal("CONFIG","cant get here")
mon=uart_mon::type_id::create("mon",this);
if(cfg.is_active)
begin
drv=uart_drv::type_id::create("drv",this);
seqr=uart_seqr::type_id::create("seqr",this);
end
uvm_top.print_topology;
endfunction
function void connect_phase(uvm_phase phase);
  if(cfg.is_active == UVM_ACTIVE) begin
    drv.seq_item_port.connect(seqr.seq_item_export);
    end
endfunction
endclass
