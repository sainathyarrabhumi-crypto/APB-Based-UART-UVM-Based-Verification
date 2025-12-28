module top;
    import uart_pkg::*;
    import uvm_pkg::*;
    `include "uvm_macros.svh";

    reg clkt;
    reg clkr;
    reg rstn; // Global Reset Signal

    // Clock Generation
    initial begin
        clkt = 0;
        clkr = 0;
        rstn = 0; // Start with Reset Active (Low)
    end
    always #5 clkt = ~clkt;   // 100 MHz
    always #10 clkr = ~clkr;  // 50 MHz

    // Generate Reset Pulse
    initial begin
        rstn = 0;
        #200;       // Hold Reset for 200ns
        rstn = 1;   // Release Reset
    end

    // Cross-coupled wires
    wire tx1_rx2; 
    wire tx2_rx1; 

    uart_if in0(clkt);
    uart_if in1(clkr);

    // Bind Global Reset to Interfaces

  assign  in0.presetn = rstn;
    assign  in1.presetn = rstn;
    // --- UART 1 (Agent 0 - 100MHz) ---
    uart_16550 a1(
        .PCLK(clkt), 
        .PRESETn(rstn), // Connect to global reset
        .PSEL(in0.psel), .PWRITE(in0.pwrite), .PENABLE(in0.penable),
        .PADDR(in0.paddr), .PWDATA(in0.pwdata), .PRDATA(in0.prdata), 
        .PREADY(in0.pready), .PSLVERR(in0.pslverr), .IRQ(in0.IRQ), .baud_o(in0.baud_o),
        .TXD(tx1_rx2), .RXD(tx2_rx1)
    );

    // --- UART 2 (Agent 1 - 50MHz) ---
    uart_16550 a2(
        .PCLK(clkr), 
        .PRESETn(rstn), // Connect to global reset
        .PSEL(in1.psel), .PWRITE(in1.pwrite), .PENABLE(in1.penable),
        .PADDR(in1.paddr), .PWDATA(in1.pwdata), .PRDATA(in1.prdata),
        .PREADY(in1.pready), .PSLVERR(in1.pslverr), .IRQ(in1.IRQ), .baud_o(in1.baud_o),
        .TXD(tx2_rx1), .RXD(tx1_rx2)
    );

    initial begin
        uvm_config_db #(virtual uart_if)::set(null,"*","vif_0",in0);
        uvm_config_db #(virtual uart_if)::set(null,"*","vif_1",in1);
        
        // Debug: Watch the Baud Output to ensure clocks are running
        $monitor("TIME: %0t | RST: %b | TX1: %b | TX2: %b", $time, rstn, tx1_rx2, tx2_rx1);
        
        run_test();
    end
endmodule