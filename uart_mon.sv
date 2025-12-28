class uart_mon extends uvm_monitor;
  `uvm_component_utils(uart_mon)

  agent_config                 cfg;
  virtual uart_if.MON_MP       vif;
  uvm_analysis_port #(uart_xtn) mon_ap;
bit [7:0] current_lcr = 8'h03;
  function new(string name="uart_mon", uvm_component parent);
    super.new(name,parent);
    mon_ap = new("mon_ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db #(agent_config)::get(this,"","agt_cfg",cfg))
      `uvm_fatal("CONFIG","cannot get agent_config")
  endfunction

  function void connect_phase(uvm_phase phase);
    vif = cfg.vif;
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      collect_data();
    end
  endtask

  task collect_data();
    uart_xtn xtn;

    // ---------------- WAIT FOR VALID APB TRANSFER ----------------
    @(vif.mon_cb);
    wait (vif.mon_cb.psel === 1'b1 &&
          vif.mon_cb.penable === 1'b1);

    // ---------------- WAIT FOR READY ----------------
    while (vif.mon_cb.pready !== 1'b1)
      @(vif.mon_cb);

    // ---------------- CREATE NEW TRANSACTION ----------------
    xtn = uart_xtn::type_id::create($sformatf("mon_xtn_%0t",$time), this);

    // ---------------- ATOMIC SAMPLE ----------------
    xtn.presetn  = vif.mon_cb.presetn;
    xtn.paddr    = vif.mon_cb.paddr;
    xtn.psel     = vif.mon_cb.psel;
    xtn.penable  = vif.mon_cb.penable;
    xtn.pwrite   = vif.mon_cb.pwrite;
    xtn.pwdata   = vif.mon_cb.pwdata;
    xtn.prdata   = vif.mon_cb.prdata;
    xtn.pready   = vif.mon_cb.pready;
    xtn.pslverr  = vif.mon_cb.pslverr;
    xtn.IRQ      = vif.mon_cb.IRQ;

    // ---------------- REGISTER DECODE ----------------
    if (xtn.paddr == 32'h0 && xtn.pwrite)
      begin
        xtn.data_in_thr = 1;
        xtn.thr.push_back(xtn.pwdata[7:0]);
      end

    if (xtn.paddr == 32'h0 && !xtn.pwrite)
      begin
        xtn.data_in_rbr = 1;
        xtn.rbr.push_back(xtn.prdata[7:0]);
      end

    if (xtn.paddr == 32'h4 && xtn.pwrite)
      xtn.ier = xtn.pwdata;

    if (xtn.paddr == 32'h8 && !xtn.pwrite)
      xtn.iir = xtn.prdata;

    if (xtn.paddr == 32'h8 && xtn.pwrite)
      xtn.fcr = xtn.pwdata[7:0];

    if (xtn.paddr == 32'hC && xtn.pwrite)
      xtn.lcr = xtn.pwdata[7:0];
    if (xtn.paddr == 32'hC && !xtn.pwrite)
  xtn.lcr = vif.mon_cb.prdata[7:0];
  
    if (xtn.paddr == 32'h10 && xtn.pwrite)
      xtn.mcr = xtn.pwdata[7:0];
    if (xtn.paddr == 32'h14 && !xtn.pwrite)
      xtn.lsr = xtn.prdata[7:0];

    if (xtn.paddr == 32'h1C && xtn.pwrite) begin
      xtn.divisor[7:0] = xtn.pwdata[7:0];
      xtn.dl_access = 1;
    end

    if (xtn.paddr == 32'h20 && xtn.pwrite) begin
      xtn.divisor[15:8] = xtn.pwdata[7:0];
      xtn.dl_access = 1;
    end

    // ---------------- PUBLISH ----------------
    `uvm_info("MONITOR","printing from monitor",UVM_LOW)
    xtn.print();
    // Add this at the start of collect_data() task
`uvm_info("MON_DEBUG", $sformatf("Monitor saw: addr=0x%0h, pwrite=%b, pwdata=0x%0h, prdata=0x%0h", 
           vif.mon_cb.paddr, vif.mon_cb.pwrite, vif.mon_cb.pwdata, vif.mon_cb.prdata), UVM_HIGH)

// And around the LCR handling
if (xtn.paddr == 32'hC) begin
    `uvm_info("MON_LCR", $sformatf("LCR %s: 0x%0h -> 0x%0h", 
              xtn.pwrite ? "write" : "read", 
              xtn.pwrite ? xtn.pwdata[7:0] : xtn.prdata[7:0],
              xtn.pwrite ? "N/A" : $sformatf("%0h", xtn.lcr)), 
              UVM_MEDIUM)
end
    mon_ap.write(xtn);
    @(vif.mon_cb);
  endtask

endclass
