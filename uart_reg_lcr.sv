class uart_reg_lcr extends uvm_reg;
    `uvm_object_utils(uart_reg_lcr)
    
    rand uvm_reg_field word_length;
    rand uvm_reg_field stop_bits;
    rand uvm_reg_field parity_enable;
    rand uvm_reg_field even_parity_select;
    rand uvm_reg_field stick_parity;
    rand uvm_reg_field break_control;
    uvm_reg_field reserved;

    function new(string name="uart_reg_lcr");
        super.new(name, 8, UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
        word_length = uvm_reg_field::type_id::create("word_length");
        word_length.configure(this, 2, 0, "RW", 0, 2'h3, 1, 0, 1);

        stop_bits = uvm_reg_field::type_id::create("stop_bits");
        stop_bits.configure(this, 1, 2, "RW", 0, 1'h0, 1, 0, 1);

        parity_enable = uvm_reg_field::type_id::create("parity_enable");
        parity_enable.configure(this, 1, 3, "RW", 0, 1'h0, 1, 0, 1);

        even_parity_select = uvm_reg_field::type_id::create("even_parity_select");
        even_parity_select.configure(this, 1, 4, "RW", 0, 1'h0, 1, 0, 1);

        stick_parity = uvm_reg_field::type_id::create("stick_parity");
        stick_parity.configure(this, 1, 5, "RW", 0, 1'h0, 1, 0, 1);

        break_control = uvm_reg_field::type_id::create("break_control");
        break_control.configure(this, 1, 6, "RW", 0, 1'h0, 1, 0, 1);

        reserved = uvm_reg_field::type_id::create("reserved");
        reserved.configure(this, 1, 7, "RW", 0, 1'h0, 1, 0, 1);
    endfunction
endclass