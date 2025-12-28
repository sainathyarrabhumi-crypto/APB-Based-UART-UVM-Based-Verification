class uart_drv extends uvm_driver #(uart_xtn);
  `uvm_component_utils(uart_drv)

  agent_config        cfg;
  virtual uart_if.DRV_MP vif;

  function new(string name="uart_drv", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(agent_config)::get(this, "", "agt_cfg", cfg))
      `uvm_fatal("CONFIG", "cannot get agent_config")
  endfunction

  function void connect_phase(uvm_phase phase);
    vif = cfg.vif;
  endfunction

  task run_phase(uvm_phase phase);
    // Reset
    

    forever begin
      uart_xtn req;

      seq_item_port.get_next_item(req);

      `uvm_info("DRIVER",
        $sformatf("DRV start addr=0x%0h write=%0b data=0x%0h",
                  req.paddr, req.pwrite, req.pwdata),
        UVM_LOW)
req.print();
      send_to_dut(req);
       
      seq_item_port.item_done();
    end
  endtask

  task send_to_dut(uart_xtn xtn);
    // ---------------- APB SETUP ----------------
    @(vif.drv_cb);
    vif.drv_cb.paddr   <= xtn.paddr;
    vif.drv_cb.pwrite  <= xtn.pwrite;
    vif.drv_cb.pwdata  <= xtn.pwdata;
    vif.drv_cb.psel    <= 1'b1;
    vif.drv_cb.penable <= 1'b0;

    // ---------------- ENABLE ----------------
    @(vif.drv_cb);
    vif.drv_cb.penable <= 1'b1;

    // ---------------- WAIT FOR READY ----------------
    while (vif.drv_cb.pready !== 1'b1)
      @(vif.drv_cb);

    // ---------------- CAPTURE RESPONSE ----------------
    xtn.pslverr = vif.drv_cb.pslverr;
    xtn.IRQ     = vif.drv_cb.IRQ;
    xtn.pready  = vif.drv_cb.pready;
    xtn.prdata  = vif.drv_cb.prdata;
    if(vif.drv_cb.pready==1 && xtn.pwrite==0)
     xtn.iir = vif.drv_cb.prdata;
    // ---------------- DEASSERT ----------------
    @(vif.drv_cb);
    vif.drv_cb.psel    <= 1'b0;
    vif.drv_cb.penable <= 1'b0;
    
    @(vif.drv_cb);
seq_item_port.put_response(xtn);
    `uvm_info("DRIVER",
      $sformatf("DRV done addr=0x%0h write=%0b prdata=0x%0h",
                xtn.paddr, xtn.pwrite, xtn.prdata),
      UVM_MEDIUM)
  endtask

endclass
