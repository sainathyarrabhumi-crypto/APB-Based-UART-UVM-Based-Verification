class uart_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(uart_scoreboard)

    uart_xtn uart1;
    uart_xtn uart2;
    uart_xtn cov_data;
    uvm_status_e status;    
    uvm_tlm_analysis_fifo #(uart_xtn) fifo_h[];
    env_config m_cfg;
    uart_reg_block regmodel;
   
    
    // --- GLOBAL QUEUES to store data history ---
    bit [7:0] thr1_q[$];
    bit [7:0] rbr1_q[$];
    bit [7:0] thr2_q[$];
    bit [7:0] rbr2_q[$];
 
    // --- SHADOW REGISTERS ---
    bit [7:0] mcr1_shadow, mcr2_shadow;
    bit [7:0] iir1_shadow, iir2_shadow;
    bit [7:0] lsr1_shadow, lsr2_shadow;
    bit [7:0] lcr_shadow;
    // Add to the class properties
bit [7:0] ier_shadow;  // For IER shadow register
bit [7:0] fcr_shadow;  // For FCR shadow register
bit [7:0] dl1_shadow;  // For DLL shadow register
bit [7:0] dl2_shadow;  // For DLM shadow register
    covergroup apb_cov;
option.per_instance=1;
adress:coverpoint cov_data.paddr{bins addr={[0:255]};}
wr_enb:coverpoint cov_data.pwrite{bins wr={1};
                                  bins rd={0};}
endgroup
covergroup lcr_cov;
option.per_instance=1;
charsize:coverpoint cov_data.lcr[1:0]{bins char_5={2'b00};
                                      bins char_8={2'b11};}
stopbit:coverpoint cov_data.lcr[2]{bins stop_1={0};
                                   bins stop_2={1};}
parity:coverpoint cov_data.lcr[3]{bins parity_0={0};
                                   bins parity_1={1};}
evenoddp:coverpoint cov_data.lcr[4]{bins even={1};
                                  bins odd={0};}                                  
endgroup   
covergroup iir_cov;
option.per_instance=1;
receiver:coverpoint cov_data.iir[3:1]{bins receiver={3'b010};
                                    bins ls={3'b011};
                                    bins to={3'b110};
                                   }
endgroup            
covergroup lsr_cov;
option.per_instance=1;
ready:coverpoint cov_data.lsr[0]{bins empfifo={1'b0};
                                bins datarec={1'b1}; }
overrun:coverpoint cov_data.lsr[1]{bins overrun={1'b1};
                                    bins nooverrun={1'b0};}
parity:coverpoint cov_data.lsr[2]{bins parity={1'b1};
                                    bins noparity={1'b0};}
framing:coverpoint cov_data.lsr[3]{bins framing={1'b1};
                                    bins noframing={1'b0};}
brk:coverpoint cov_data.lsr[4]{bins brek={1'b1};
                                    bins nobrek={1'b0};}
c:coverpoint cov_data.lsr[5]{bins c1={1'b1};
bins c2={1'b0};}                                                               
endgroup
covergroup ier_cov;
option.per_instance=1;
rt:coverpoint cov_data.ier[0]{bins enb={1};
bins dis={0};}
thri:coverpoint cov_data.ier[1]{bins enb={1};
bins dis={0};}
lsri:coverpoint cov_data.ier[2]{bins enb={1};
bins dis={0};}
ier_rst:coverpoint cov_data.ier[7:0]{bins rst={8'b00000000};}
endgroup 
covergroup fcr_cov;
option.per_instance=1;
rfifo:coverpoint cov_data.fcr[1]{bins dis={0};
bins rst={1};}
tfifo:coverpoint cov_data.fcr[2]{bins dis={0};
bins rst={1};}
trg:coverpoint cov_data.fcr[7:6]{bins one={2'b00};
//bins four={2'b01};
bins eight={2'b10};
bins fourteen={2'b11};}
endgroup  
covergroup mcr_cov;
option.per_instance=1;
lb:coverpoint cov_data.mcr[4]{bins enb={1};
bins dis={0};}
rst:coverpoint cov_data.mcr[7:0]{bins rst={8'b00000000};}
endgroup     

    function new(string name, uvm_component parent);
        super.new(name, parent);
        apb_cov=new(); lcr_cov=new(); iir_cov=new(); lsr_cov=new();
        ier_cov=new(); fcr_cov=new(); mcr_cov=new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(env_config)::get(this, "", "m_cfg",m_cfg))
            `uvm_fatal("GET_CFG", "Failed to get configuration")
        fifo_h= new[2];
        foreach(fifo_h[i])
            fifo_h[i] = new($sformatf("fifo_h[%0d]", i), this);
            regmodel=m_cfg.regmodel;
    endfunction

    task run_phase(uvm_phase phase);
        fork
            forever begin           
                fifo_h[0].get(uart1);
                
               
                
                // Capture Data
                foreach(uart1.thr[i]) thr1_q.push_back(uart1.thr[i]);
                foreach(uart1.rbr[i]) rbr1_q.push_back(uart1.rbr[i]);

                // Capture Status
                if(uart1.paddr == 32'h10) mcr1_shadow = uart1.mcr;
                if((uart1.paddr==32'h08) && (uart1.iir != 0) && (uart1.pwrite==0)) iir1_shadow = uart1.iir; 
                if(uart1.paddr == 32'h14 &&(uart1.pwrite==0))
                lsr1_shadow = lsr1_shadow | uart1.lsr; 
               // In scoreboard's run_phase
if (uart1.paddr == 32'hC) begin
    lcr_shadow = uart1.lcr;
    // In run_phase, add these updates where appropriate
if(uart1.paddr == 32'h04 ) ier_shadow = uart1.ier;
if(uart1.paddr == 32'h08) fcr_shadow = uart1.fcr;
if(uart1.paddr == 32'h1C ) dl1_shadow = uart1.divisor[7:0];
if(uart1.paddr == 32'h20 ) dl2_shadow = uart1.divisor[15:8];
    `uvm_info("SB_DEBUG", $sformatf("Updated lcr_shadow to 0x%0h", lcr_shadow), UVM_MEDIUM)
end
                
                cov_data=uart1;
                apb_cov.sample(); lcr_cov.sample(); iir_cov.sample(); lsr_cov.sample();
                ier_cov.sample(); fcr_cov.sample(); mcr_cov.sample();
                ral;
                 `uvm_info("SCOREBOARD",$sformatf("printing from scoreboard of u1 %s",uart1.sprint()), UVM_LOW)
            end
            forever begin
                fifo_h[1].get(uart2);
                
               
                // Capture Data
                foreach(uart2.thr[i]) thr2_q.push_back(uart2.thr[i]);
                foreach(uart2.rbr[i]) rbr2_q.push_back(uart2.rbr[i]);

                // Capture Status
                if(uart2.paddr == 32'h10 && uart2.pwrite) mcr2_shadow = uart2.mcr;
                if(uart2.iir != 0) iir2_shadow = uart2.iir;
                lsr2_shadow = lsr2_shadow | uart2.lsr;
                
                cov_data=uart2;
                apb_cov.sample(); lcr_cov.sample(); iir_cov.sample(); lsr_cov.sample();
                ier_cov.sample(); fcr_cov.sample(); mcr_cov.sample();
                
                 `uvm_info("SCOREBOARD",$sformatf("printing from scoreboard of u2 %s",uart2.sprint()), UVM_LOW)
            end
        join_none
    endtask

    function void check_phase(uvm_phase phase);
        $display("values of thr1 %p", thr1_q);
        $display("values of thr2 %p", thr2_q);
        $display("values of rbr1 %p", rbr1_q);
        $display("values of rbr2 %p", rbr2_q);
if((iir1_shadow[3:1]==3'b010) || (iir2_shadow[3:1]==3'b010))//either of receiver interrupt high
begin
if((mcr1_shadow[4]==0) || (mcr2_shadow[4]==0))//normal mode either
begin
if((thr1_q.size==0) || (thr2_q.size==0))
begin
if((thr1_q==rbr2_q)||(rbr1_q==thr2_q))//half duplex
`uvm_info(get_type_name(),"\n scoreboard half duplex check passed", UVM_LOW)
else
`uvm_info(get_type_name(),"\n scoreboard half duplex check failed", UVM_LOW)
end
else
begin
if((thr1_q==rbr2_q)&&(rbr1_q==thr2_q))//full duplex
`uvm_info(get_type_name(),"\n scoreboard full duplex check passed", UVM_LOW)
else
`uvm_info(get_type_name(),"\n scoreboard full duplex check failed", UVM_LOW)
end
end
else
if((thr1_q==rbr1_q)||(thr2_q==rbr2_q))//loopback mode
`uvm_info(get_type_name(),"\n scoreboard loopback mode check passed", UVM_LOW)
else
`uvm_info(get_type_name(),"\n scoreboard loopback mode check failed", UVM_LOW)
end


if((iir1_shadow[3:1]==3'b011) || (iir2_shadow[3:1]==3'b011))//reciever data available and receivevr ls interrupt high either of uart1 or uart2
begin
if((lsr1_shadow[1]==1) || (lsr2_shadow[1]==1)) //overrun error
`uvm_info(get_type_name(),"\n scoreboard overrun error ", UVM_LOW)
if((lsr1_shadow[2]==1) || (lsr2_shadow[2]==1)) //parity error
`uvm_info(get_type_name(),"\n scoreboard parity error ", UVM_LOW)   
if((lsr1_shadow[3]==1) || (lsr2_shadow[3]==1)) //framing error
`uvm_info(get_type_name(),"\n scoreboard framing error ", UVM_LOW)
if((lsr1_shadow[4]==1) || (lsr2_shadow[4]==1)) //break error
`uvm_info(get_type_name(),"\n scoreboard break error ", UVM_LOW)
end

if((iir1_shadow[3:1]==3'b110) || (iir2_shadow[3:1]==3'b110))//timeout error
`uvm_info(get_type_name(),"\n scoreboard timeout error ", UVM_LOW)
if((iir1_shadow[3:1]==3'b001) || (iir2_shadow[3:1]==3'b001))//transmitter holding register empty
`uvm_info(get_type_name(),"\n scoreboard transmitter holding register empty ", UVM_LOW)
if((thr1_q.size==0)||(thr2_q.size==0))
`uvm_info(get_type_name(),"\n no data available to display", UVM_LOW)
endfunction
task ral;
    // Individual register variables
    bit [7:0] reg_lcr, reg_mcr, reg_iir, reg_lsr, reg_ier, reg_dll, reg_dlm;
    
    // LCR Check
    regmodel.lcr.read(status, reg_lcr, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("LCR - RAL: 0x%0h, Shadow: 0x%0h", reg_lcr, lcr_shadow), UVM_MEDIUM)
    if(lcr_shadow === reg_lcr)
        `uvm_info("REG_COMP", "LCR check passed", UVM_LOW)
    else
        `uvm_error("REG_COMP", $sformatf("LCR mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_lcr, lcr_shadow))
    
    // MCR Check
    regmodel.mcr.read(status, reg_mcr, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("MCR - RAL: 0x%0h, Shadow: 0x%0h", reg_mcr, mcr1_shadow), UVM_MEDIUM)
    if(mcr1_shadow === reg_mcr)
        `uvm_info("REG_COMP", "MCR check passed", UVM_LOW)
    else
        `uvm_error("REG_COMP", $sformatf("MCR mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_mcr, mcr1_shadow))

    // IIR Check
    regmodel.iir.read(status, reg_iir, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("IIR - RAL: 0x%0h, Shadow: 0x%0h", reg_iir, iir1_shadow), UVM_MEDIUM)
    if(iir1_shadow === reg_iir)
        `uvm_info("REG_COMP", "IIR check passed", UVM_LOW)
    else
        `uvm_warning("REG_COMP", $sformatf("IIR mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_iir, iir1_shadow))

    // LSR Check
    regmodel.lsr.read(status, reg_lsr, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("LSR - RAL: 0x%0h, Shadow: 0x%0h", reg_lsr, lsr1_shadow), UVM_MEDIUM)
    if(lsr1_shadow === reg_lsr)
        `uvm_info("REG_COMP", "LSR check passed", UVM_LOW)
    else
        `uvm_warning("REG_COMP", $sformatf("LSR mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_lsr, lsr1_shadow))

    // IER Check
    regmodel.ier.read(status, reg_ier, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("IER - RAL: 0x%0h, Shadow: 0x%0h", reg_ier, ier_shadow), UVM_MEDIUM)
    if(ier_shadow === reg_ier)
        `uvm_info("REG_COMP", "IER check passed", UVM_LOW)
    else
        `uvm_warning("REG_COMP", $sformatf("IER mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_ier, ier_shadow))

    // FCR Check (write-only)
    `uvm_info("REG_DEBUG", $sformatf("FCR - Shadow: 0x%0h", fcr_shadow), UVM_MEDIUM)
    `uvm_info("REG_COMP", "FCR is write-only, only shadow value available", UVM_LOW)

    // DLL and DLM Checks
    regmodel.dll.read(status, reg_dll, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("DLL - RAL: 0x%0h, Shadow: 0x%0h", reg_dll, dl1_shadow), UVM_MEDIUM)
    if(dl1_shadow === reg_dll)
        `uvm_info("REG_COMP", "DLL check passed", UVM_LOW)
    else
        `uvm_warning("REG_COMP", $sformatf("DLL mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_dll, dl1_shadow))
    
    regmodel.dlm.read(status, reg_dlm, UVM_BACKDOOR, .map(regmodel.default_map));
    `uvm_info("REG_DEBUG", $sformatf("DLM - RAL: 0x%0h, Shadow: 0x%0h", reg_dlm, dl2_shadow), UVM_MEDIUM)
    if(dl2_shadow === reg_dlm)
        `uvm_info("REG_COMP", "DLM check passed", UVM_LOW)
    else
        `uvm_warning("REG_COMP", $sformatf("DLM mismatch! RAL: 0x%0h, Shadow: 0x%0h", reg_dlm, dl2_shadow))

endtask
endclass