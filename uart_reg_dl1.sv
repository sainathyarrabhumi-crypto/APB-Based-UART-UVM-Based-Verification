class uart_reg_dll extends uvm_reg;
    `uvm_object_utils(uart_reg_dll)
    
    // Fields
    rand uvm_reg_field divisor_lsb;  // Bits 7:0: Divisor Latch LSB

    function new(string name = "dll");
        super.new(.name(name), .n_bits(8), .has_coverage(UVM_NO_COVERAGE));
    endfunction

    function void build();
        // Bits 7:0: Divisor Latch LSB
        divisor_lsb = uvm_reg_field::type_id::create("divisor_lsb");
        divisor_lsb.configure(
            .parent(this),
            .size(8),
            .lsb_pos(0),
            .access("RW"),
            .volatile(0),
            .reset(8'h01),  // Default value (may vary based on system clock)
            .has_reset(1),
            .is_rand(1),    // Allow randomization for testing
            .individually_accessible(0)
        );
    endfunction
endclass