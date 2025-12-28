class uart_reg_mcr extends uvm_reg;
  `uvm_object_utils(uart_reg_mcr)
  
  uvm_reg_field reserved0;
  rand uvm_reg_field loopback;
  uvm_reg_field reserved1;
  
  function new(string name = "mcr");
    super.new(.name(name), .n_bits(8), .has_coverage(UVM_NO_COVERAGE));
  endfunction
  
  function void build();
    // Reserved bits [3:0]
    reserved0 = uvm_reg_field::type_id::create("reserved0");
    reserved0.configure(
      .parent(this),
      .size(4),        // 4 bits for reserved field
      .lsb_pos(0),     // bits [3:0]
      .access("RW"),   // Read/Write access
      .volatile(0),
      .reset(4'h0),
      .has_reset(1),
      .is_rand(0),
      .individually_accessible(0)
    );
    
    // Loopback mode bit [4]
    loopback = uvm_reg_field::type_id::create("loopback");
    loopback.configure(
      .parent(this),
      .size(1),        // 1 bit for loopback
      .lsb_pos(4),     // bit 4
      .access("RW"),   // Read/Write access
      .volatile(0),
      .reset(1'b0),
      .has_reset(1),
      .is_rand(1),     // Randomizable
      .individually_accessible(0)
    );
    
    // Reserved bits [7:5]
    reserved1 = uvm_reg_field::type_id::create("reserved1");
    reserved1.configure(
      .parent(this),
      .size(3),        // 3 bits for reserved field
      .lsb_pos(5),     // bits [7:5]
      .access("RW"),   // Read/Write access
      .volatile(0),
      .reset(3'b000),
      .has_reset(1),
      .is_rand(0),
      .individually_accessible(0)
    );
  endfunction
endclass