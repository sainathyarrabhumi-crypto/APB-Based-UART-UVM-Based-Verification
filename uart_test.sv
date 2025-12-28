class base_test extends uvm_test;
`uvm_component_utils(base_test)
uart_env env;
uart_reg_block regmodel;
env_config m_cfg;
agent_config cfg[];
int no_of_agts=2;
function new(string name="base_test",uvm_component parent);
super.new(name,parent);
endfunction
function void config_uart();
cfg=new[no_of_agts];
foreach(cfg[i]) begin
    cfg[i]=agent_config::type_id::create($sformatf("cfg[%0d]",i));
if(!uvm_config_db #(virtual uart_if)::get(null,"",$sformatf("vif_%0d",i),cfg[i].vif))
`uvm_fatal("CONFIG","cant get into testfile")
cfg[i].is_active=UVM_ACTIVE;
m_cfg.cfg[i]=cfg[i];
end
m_cfg.no_of_agts=no_of_agts;
endfunction
function void build_phase(uvm_phase phase);
m_cfg=env_config::type_id::create("m_cfg");
m_cfg.cfg=new[no_of_agts];
config_uart();
super.build_phase(phase);
uvm_config_db #(env_config)::set(this,"*","m_cfg",m_cfg);
regmodel=uart_reg_block::type_id::create("regmodel",this);
regmodel.build();

m_cfg.regmodel=this.regmodel;
env=uart_env::type_id::create("env",this);
endfunction
endclass
class fd_test extends base_test;
seq1 fd_seq1;
seq2 fd_seq2;
`uvm_component_utils(fd_test)
function new(string name="fd_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
fd_seq1=seq1::type_id::create("fd_seq1");
fd_seq2=seq2::type_id::create("fd_seq2");
fork
begin
fd_seq1.start(env.agt[0].seqr);
end
begin
fd_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class hd_test extends base_test;
seq3 hd_seq1;
seq4 hd_seq2;
`uvm_component_utils(hd_test)
function new(string name="hd_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
hd_seq1=seq3::type_id::create("hd_seq1");
hd_seq2=seq4::type_id::create("hd_seq2");
fork
begin
hd_seq1.start(env.agt[0].seqr);
end
begin
hd_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class lb_test extends base_test;
seq5 lb_seq1;
seq6 lb_seq2;
`uvm_component_utils(lb_test)
function new(string name="lb_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
lb_seq1=seq5::type_id::create("lb_seq1");
lb_seq2=seq6::type_id::create("lb_seq2");
fork
begin
lb_seq1.start(env.agt[0].seqr);
end
begin
lb_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class pr_test extends base_test;
seq7 pr_seq1;
seq8 pr_seq2;
`uvm_component_utils(pr_test)
function new(string name="pr_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
pr_seq1=seq7::type_id::create("pr_seq1");
pr_seq2=seq8::type_id::create("pr_seq2");
fork
begin
pr_seq1.start(env.agt[0].seqr);
end
begin
pr_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class br_test extends base_test;
seq9 br_seq1;
seq10 br_seq2;
`uvm_component_utils(br_test)
function new(string name="br_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
br_seq1=seq9::type_id::create("br_seq1");
br_seq2=seq10::type_id::create("br_seq2");
fork
begin
br_seq1.start(env.agt[0].seqr);
end
begin
br_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class or_test extends base_test;
seq11 or_seq1;
seq12 or_seq2;
`uvm_component_utils(or_test)
function new(string name="or_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
or_seq1=seq11::type_id::create("or_seq1");
or_seq2=seq12::type_id::create("or_seq2");
fork
begin
or_seq1.start(env.agt[0].seqr);
end
begin
or_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class fr_test extends base_test;
seq13 fr_seq1;
seq14 fr_seq2;
`uvm_component_utils(fr_test)
function new(string name="fr_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
fr_seq1=seq13::type_id::create("fr_seq1");
fr_seq2=seq14::type_id::create("fr_seq2");
fork
begin
fr_seq1.start(env.agt[0].seqr);
end
begin
fr_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class em_test extends base_test;
seq15 em_seq1;
seq16 em_seq2;
`uvm_component_utils(em_test)
function new(string name="em_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
em_seq1=seq15::type_id::create("em_seq1");
em_seq2=seq16::type_id::create("em_seq2");
fork
begin
em_seq1.start(env.agt[0].seqr);
end
begin
em_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass
class tr_test extends base_test;
seq17 tr_seq1;
seq18 tr_seq2;
`uvm_component_utils(tr_test)
function new(string name="tr_test",uvm_component parent);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);
tr_seq1=seq17::type_id::create("tr_seq1");
tr_seq2=seq18::type_id::create("tr_seq2");
fork
begin
tr_seq1.start(env.agt[0].seqr);
end
begin
tr_seq2.start(env.agt[1].seqr);
end
join
phase.drop_objection(this);
endtask
endclass