class uart_reg_ier extends uvm_reg;
    `uvm_object_utils(uart_reg_ier)
    
    rand uvm_reg_field rx_interrupt_enable;
    rand uvm_reg_field tx_interrupt_enable;
    rand uvm_reg_field rx_line_status_enable;
    rand uvm_reg_field ms_interrupt_enable;
    uvm_reg_field reserved;

    function new(string name="uart_reg_ier");
        super.new(name, 8, UVM_NO_COVERAGE);
    endfunction
   
    virtual function void build();
        rx_interrupt_enable = uvm_reg_field::type_id::create("rx_interrupt_enable");
        rx_interrupt_enable.configure(this, 1, 0, "RW", 0, 1'h0, 1, 0, 1);

        tx_interrupt_enable = uvm_reg_field::type_id::create("tx_interrupt_enable");
        tx_interrupt_enable.configure(this, 1, 1, "RW", 0, 1'h0, 1, 0, 1);

        rx_line_status_enable = uvm_reg_field::type_id::create("rx_line_status_enable");
        rx_line_status_enable.configure(this, 1, 2, "RW", 0, 1'h0, 1, 0, 1);

        ms_interrupt_enable = uvm_reg_field::type_id::create("ms_interrupt_enable");
        ms_interrupt_enable.configure(this, 1, 3, "RW", 0, 1'h0, 1, 0, 1);

        reserved = uvm_reg_field::type_id::create("reserved");
        reserved.configure(this, 4, 4, "RO", 0, 4'h0, 1, 0, 1);
    endfunction
endclass