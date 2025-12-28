class uart_reg_lsr extends uvm_reg;
    `uvm_object_utils(uart_reg_lsr)
    
    // Fields
    uvm_reg_field data_ready;         // Bit 0
    uvm_reg_field overrun_error;      // Bit 1
    uvm_reg_field parity_error;       // Bit 2
    uvm_reg_field framing_error;      // Bit 3
    uvm_reg_field break_interrupt;    // Bit 4
    uvm_reg_field tx_holding_empty;   // Bit 5
    uvm_reg_field tx_empty;           // Bit 6
    uvm_reg_field fifo_error;         // Bit 7

    function new(string name = "lsr");
        super.new(.name(name), .n_bits(8), .has_coverage(UVM_NO_COVERAGE));
    endfunction

    function void build();
        // Bit 0: Data Ready (DR) indicator
        data_ready = uvm_reg_field::type_id::create("data_ready");
        data_ready.configure(
            .parent(this),
            .size(1),
            .lsb_pos(0),
            .access("RO"),
            .volatile(1),  // Volatile as it changes when data is received
            .reset(1'b0),  // Default to no data ready
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 1: Overrun Error (OE) indicator
        overrun_error = uvm_reg_field::type_id::create("overrun_error");
        overrun_error.configure(
            .parent(this),
            .size(1),
            .lsb_pos(1),
            .access("RO"),
            .volatile(1),  // Volatile as it changes on overrun
            .reset(1'b0),  // Default to no overrun
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 2: Parity Error (PE) indicator
        parity_error = uvm_reg_field::type_id::create("parity_error");
        parity_error.configure(
            .parent(this),
            .size(1),
            .lsb_pos(2),
            .access("RO"),
            .volatile(1),  // Volatile as it changes on parity error
            .reset(1'b0),  // Default to no parity error
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 3: Framing Error (FE) indicator
        framing_error = uvm_reg_field::type_id::create("framing_error");
        framing_error.configure(
            .parent(this),
            .size(1),
            .lsb_pos(3),
            .access("RO"),
            .volatile(1),  // Volatile as it changes on framing error
            .reset(1'b0),  // Default to no framing error
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 4: Break Interrupt (BI) indicator
        break_interrupt = uvm_reg_field::type_id::create("break_interrupt");
        break_interrupt.configure(
            .parent(this),
            .size(1),
            .lsb_pos(4),
            .access("RO"),
            .volatile(1),  // Volatile as it changes on break condition
            .reset(1'b0),  // Default to no break
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 5: Transmitter Holding Register Empty (THRE) indicator
        tx_holding_empty = uvm_reg_field::type_id::create("tx_holding_empty");
        tx_holding_empty.configure(
            .parent(this),
            .size(1),
            .lsb_pos(5),
            .access("RO"),
            .volatile(1),  // Volatile as it changes when THR is written to
            .reset(1'b1),  // Default to THR empty
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 6: Transmitter Empty (TEMT) indicator
        tx_empty = uvm_reg_field::type_id::create("tx_empty");
        tx_empty.configure(
            .parent(this),
            .size(1),
            .lsb_pos(6),
            .access("RO"),
            .volatile(1),  // Volatile as it changes when transmitter is empty
            .reset(1'b1),  // Default to transmitter empty
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );

        // Bit 7: Error in RCVR FIFO
        fifo_error = uvm_reg_field::type_id::create("fifo_error");
        fifo_error.configure(
            .parent(this),
            .size(1),
            .lsb_pos(7),
            .access("RO"),
            .volatile(1),  // Volatile as it changes on FIFO error
            .reset(1'b0),  // Default to no FIFO error
            .has_reset(1),
            .is_rand(0),
            .individually_accessible(0)
        );
    endfunction
endclass