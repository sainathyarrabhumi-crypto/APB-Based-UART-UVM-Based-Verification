class uart_reg_dlm extends uvm_reg;
    `uvm_object_utils(uart_reg_dlm)
    
    // Fields
    rand uvm_reg_field divisor_msb;  // Bits 7:0: Divisor Latch MSB

    function new(string name = "dlm");
        super.new(.name(name), .n_bits(8), .has_coverage(UVM_NO_COVERAGE));
    endfunction

    function void build();
        // Bits 7:0: Divisor Latch MSB
        divisor_msb = uvm_reg_field::type_id::create("divisor_msb");
        divisor_msb.configure(
            .parent(this),
            .size(8),
            .lsb_pos(0),
            .access("RW"),
            .volatile(0),
            .reset(8'h00),  // Default value (may vary based on system clock)
            .has_reset(1),
            .is_rand(1),    // Allow randomization for testing
            .individually_accessible(0)
        );
    endfunction
endclass