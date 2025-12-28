class uart_reg_iir extends uvm_reg;
    `uvm_object_utils(uart_reg_iir)
    
    // Fields
    uvm_reg_field interrupt_pending; // Bit 0
    uvm_reg_field interrupt_id;      // Bits 3:1
    uvm_reg_field reserved;          // Bits 5:4 (always 0)
    uvm_reg_field fifo_status;       // Bits 7:6 (always 1)

    function new(string name = "iir");
        super.new(.name(name), .n_bits(8), .has_coverage(UVM_NO_COVERAGE));
    endfunction

    function void build();
        // Bit 0: Interrupt Pending Status
        interrupt_pending = uvm_reg_field::type_id::create("interrupt_pending");
        interrupt_pending.configure(
            .parent(this),
            .size(1),
            .lsb_pos(0),
            .access("RO"),
            .volatile(1),  // Volatile as it changes based on interrupt status
            .reset(1'b1),  // Default to no interrupt pending
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bits 3:1: Interrupt ID
        interrupt_id = uvm_reg_field::type_id::create("interrupt_id");
        interrupt_id.configure(
            .parent(this),
            .size(3),
            .lsb_pos(1),
            .access("RO"),
            .volatile(1),   // Volatile as it changes based on interrupt status
            .reset(3'b000), // Default to no interrupt
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bits 5:4: Reserved (always 0)
        reserved = uvm_reg_field::type_id::create("reserved");
        reserved.configure(
            .parent(this),
            .size(2),
            .lsb_pos(4),
            .access("RO"),
            .volatile(0),
            .reset(2'b00),
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bits 7:6: FIFO Status (always 1)
        fifo_status = uvm_reg_field::type_id::create("fifo_status");
        fifo_status.configure(
            .parent(this),
            .size(2),
            .lsb_pos(6),
            .access("RO"),
            .volatile(0),
            .reset(2'b11),  // Always '11' for FIFO enabled
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );
    endfunction
endclass