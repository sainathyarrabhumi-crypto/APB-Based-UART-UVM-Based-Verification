class uart_reg_fcr extends uvm_reg;
`uvm_object_utils(uart_reg_fcr)
    rand uvm_reg_field fifo_enable;
    rand uvm_reg_field rx_fifo_reset;
    rand uvm_reg_field tx_fifo_reset;
    rand uvm_reg_field dma_mode_select;
    rand uvm_reg_field rx_fifo_trigger_level;

    function new(string name="uart_reg_fcr");
        super.new(name, 8, UVM_NO_COVERAGE);
    endfunction
   
    virtual function void build();
        fifo_enable = uvm_reg_field::type_id::create("fifo_enable");
        fifo_enable.configure(this, 1, 0, "RW", 0, 1'h0, 1, 0, 1);

        rx_fifo_reset = uvm_reg_field::type_id::create("rx_fifo_reset");
        rx_fifo_reset.configure(this, 1, 1, "WO", 0, 1'h0, 1, 0, 1);

        tx_fifo_reset = uvm_reg_field::type_id::create("tx_fifo_reset");
        tx_fifo_reset.configure(this, 1, 2, "WO", 0, 1'h0, 1, 0, 1);

        dma_mode_select = uvm_reg_field::type_id::create("dma_mode_select");
        dma_mode_select.configure(this, 1, 3, "RW", 0, 1'h0, 1, 0, 1);

        rx_fifo_trigger_level = uvm_reg_field::type_id::create("rx_fifo_trigger_level");
        rx_fifo_trigger_level.configure(this, 2, 6, "RW", 0, 2'h0, 1, 0, 1);
    endfunction
endclass : uart_reg_fcr