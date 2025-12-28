class uart_env extends uvm_env;
`uvm_component_utils(uart_env)
agent agt[];
env_config m_cfg;
uart_scoreboard sb;
function new(string name="uart_env",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db #(env_config)::get(this,"","m_cfg",m_cfg))
`uvm_fatal("CONFIG","cant get here")
agt=new[m_cfg.no_of_agts];
foreach(agt[i]) begin
 uvm_config_db #(agent_config)::set(this,$sformatf("agt[%0d]*",i), "agt_cfg", m_cfg.cfg[i]);
agt[i]=agent::type_id::create($sformatf("agt[%0d]",i),this);
end
sb=uart_scoreboard::type_id::create("sb",this);
endfunction
function void connect_phase(uvm_phase phase);
foreach(agt[i])
agt[i].mon.mon_ap.connect(sb.fifo_h[i].analysis_export);
endfunction
endclass

