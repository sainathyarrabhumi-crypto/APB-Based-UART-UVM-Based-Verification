class uart_reg_block extends uvm_reg_block;
    `uvm_object_utils(uart_reg_block)
    uvm_reg_map default_map;
    uart_reg_lcr lcr;
    uart_reg_dlm dlm;
    uart_reg_dll dll;
    uart_reg_mcr mcr;
    uart_reg_ier ier;
    uart_reg_fcr fcr;
    uart_reg_lsr lsr;
    uart_reg_iir iir;
    
    function new(string name="uart_reg_block");
        super.new(name, UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        // Create and configure LCR (Line Control Register)
        lcr = uart_reg_lcr::type_id::create("lcr");
        lcr.build();
        lcr.configure(this);
        
        // Create and configure DLM (Divisor Latch MSB)
        dlm = uart_reg_dlm::type_id::create("dlm");
        dlm.build();
        dlm.configure(this);
        
        // Create and configure DL1 (Divisor Latch LSB)
        dll = uart_reg_dll::type_id::create("dll");
        dll.build();
        dll.configure(this);
        
        // Create and configure MCR (Modem Control Register)
        mcr = uart_reg_mcr::type_id::create("mcr");
        mcr.build();
        mcr.configure(this);
        
        // Create and configure IER (Interrupt Enable Register)
        ier = uart_reg_ier::type_id::create("ier");
        ier.build();
        ier.configure(this);
        
        // Create and configure FCR (FIFO Control Register)
        fcr = uart_reg_fcr::type_id::create("fcr");
        fcr.build();
        fcr.configure(this);
        
        // Create and configure LSR (Line Status Register)
        lsr = uart_reg_lsr::type_id::create("lsr");
        lsr.build();
        lsr.configure(this);
        
        // Create and configure IIR (Interrupt Identification Register)
        iir = uart_reg_iir::type_id::create("iir");
        iir.build();
        iir.configure(this);

        // Create default map
        default_map = create_map("default_map", 0, 4, UVM_LITTLE_ENDIAN);
        
        // Add registers to map with appropriate offsets and access rights
        default_map.add_reg(dll,  'h1c, "RW"); // DLL (DLAB=1) or RBR/THR (DLAB=0)
        default_map.add_reg(dlm,  'h20, "RW"); // DLM (DLAB=1) or IER (DLAB=0)
        default_map.add_reg(iir,  'h08, "RO"); // IIR (RO) or FCR (WO)
        default_map.add_reg(fcr,  'h08, "WO"); // FCR (WO) - same address as IIR
        default_map.add_reg(lcr,  'h0C, "RW"); // LCR
        default_map.add_reg(mcr,  'h10, "RW"); // MCR
        default_map.add_reg(lsr,  'h14, "RO"); // LSR
        default_map.add_reg(ier,  'h04, "RW"); // IER (DLAB=0)

        // Add HDL paths for backdoor access
        
        
       // In uart_scoreboard.sv, update the add_hdl_path_slice calls:

// In the build() function of uart_reg_block:
// 1. Line Control Register
// Matches: reg[7:0] LCR;
lcr.add_hdl_path_slice("LCR", 0, 8); 

// 2. Divisor Latch MSB
// Matches: reg[15:0] DIVISOR; (Upper 8 bits)
dlm.add_hdl_path_slice("DIVISOR", 8, 8); 

// 3. Divisor Latch LSB
// Matches: reg[15:0] DIVISOR; (Lower 8 bits)
dll.add_hdl_path_slice("DIVISOR", 0, 8); 

// 4. Modem Control Register
// Matches: reg[4:0] MCR;
mcr.add_hdl_path_slice("MCR", 0, 5); 

// 5. Interrupt Enable Register
// Matches: reg[3:0] IER;
ier.add_hdl_path_slice("IER", 0, 4); 

// 6. FIFO Control Register
// Matches: reg[7:0] FCR;
fcr.add_hdl_path_slice("FCR", 0, 8); 

// 7. Line Status Register
// Matches: reg[3:0] LSR;
lsr.add_hdl_path_slice("LSR", 0, 4); 

// 8. Interrupt Identification Register
// Matches: reg[3:0] IIR;
iir.add_hdl_path_slice("IIR", 0, 4); 

// Configuration Block
// Ensure "top.a1" is the path to the uart_16550 instance
// "control" is the instance name of uart_register_file inside uart_16550 [cite: 263]
add_hdl_path("top.a1.control", "RTL");
add_hdl_path("top.a1.control", "BACKDOOR");

lock_model();
    endfunction
endclass