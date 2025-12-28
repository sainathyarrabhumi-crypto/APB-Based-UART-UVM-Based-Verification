class uart_xtn extends uvm_sequence_item;
`uvm_object_utils(uart_xtn)
rand bit[31:0]paddr;
logic presetn;
logic penable;
logic psel;
rand bit[31:0]pwdata;
rand bit pwrite;
logic pready;
bit[31:0]prdata;
logic pslverr;
bit IRQ;
logic TXD;
logic RXD;
logic buad_o;
bit [7:0]thr[$];
bit [7:0]rbr[$];
bit [7:0]fcr;
bit [7:0]lcr;
bit [7:0]lsr;
bit [7:0]ier;
bit [7:0]iir;
bit [7:0]mcr;
bit [15:0]divisor;
bit data_in_thr;
bit data_in_rbr;
bit dl_access;
 function new(string name="uart_xtn");
    super.new(name);
    // ---- CRITICAL DEFAULTS ----
    presetn = 1'b1;
    psel    = 1'b1;
    penable = 1'b1;
    pwrite  = 1'b0;
    paddr   = '0;
    pwdata  = '0;
  endfunction

function void do_print(uvm_printer printer);
    super.do_print(printer);


    printer.print_field("presetn",this.presetn,1,UVM_DEC);
    printer.print_field("paddr",this.paddr,32,UVM_DEC);
    printer.print_field("psel",this.psel,1,UVM_DEC);
    printer.print_field("penable",this.penable,1,UVM_DEC);
    printer.print_field("pwdata",this.pwdata,32,UVM_DEC);
    printer.print_field("pready",this.pready,1,UVM_DEC);
    printer.print_field("prdata",this.prdata,32,UVM_DEC);
    printer.print_field("pslverr",this.pslverr,1,UVM_DEC);
    printer.print_field("IRQ",this.IRQ,1,UVM_DEC);

    foreach(rbr[i])
    begin
        printer.print_field($sformatf("rbr[%0d]",i),this.rbr[i], 8, UVM_DEC);
    end

    foreach(thr[i])
    begin
        printer.print_field($sformatf("thr[%0d]",i), this.thr[i], 8, UVM_DEC);
    end

    printer.print_field("ier", this.ier,8,UVM_BIN);
    printer.print_field("iir", this.iir,8,UVM_BIN);
    printer.print_field("fcr", this.fcr,8,UVM_BIN);
    printer.print_field("lcr", this.lcr,8,UVM_BIN);
    printer.print_field("lsr", this.lsr,8,UVM_BIN);
    printer.print_field("mcr", this.mcr,8,UVM_BIN);
    printer.print_field("divisor", this.divisor,16,UVM_DEC);
    printer.print_field("dl_access", this.dl_access,1,UVM_DEC);
    printer.print_field("data_in_thr", this.data_in_thr,1,UVM_DEC);
    printer.print_field("data_in_rbr", this.data_in_rbr,1,UVM_DEC);

endfunction
                  
endclass
