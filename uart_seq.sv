class base_seq extends uvm_sequence #(uart_xtn);
`uvm_object_utils(base_seq)
function new(string name="base_seq");
super.new(name);
endfunction
endclass
//full_duplex
class seq1 extends base_seq;
    `uvm_object_utils(seq1)
    function new(string name="seq1");
        super.new(name);
    endfunction

    task body;
        int i;
        bit data_received = 0;
        req=uart_xtn::type_id::create("req");

        // --- CONFIGURATION (Agent 0 - 100MHz) ---
        // 1. Divisors
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;}); finish_item(req); get_response(rsp);
        
        // 2. LCR
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);
        
        // 3. MCR (CRITICAL ADDITION: Enable OUT2/RTS/DTR to allow Interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // 4. FCR
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h06;}); finish_item(req); get_response(rsp);
        
        // 5. IER
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h01;}); finish_item(req); get_response(rsp);

        // --- SYNC DELAY ---
        #20000;

        // --- TRANSMIT ---
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:50]};}); finish_item(req); get_response(rsp);

        // --- POLLING LOOP ---
        for(i=0; i<100; i++) begin
            #100000; 
            
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp); 

            // FIX: Mask with 0x0F to ignore FIFO status bits (7:6)
            if((rsp.prdata & 32'h000F) == 4'h4) begin
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
            else if((rsp.prdata & 32'h000F) == 4'h6) begin
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
        end

        if(!data_received) `uvm_error("SEQ1", "Timed out waiting for data")
    endtask
endclass

class seq2 extends base_seq;
    `uvm_object_utils(seq2)
    function new(string name="seq2");
        super.new(name);
    endfunction

    task body;
        int i;
        bit data_received = 0;
        req=uart_xtn::type_id::create("req");

        // --- CONFIGURATION (Agent 1 - 50MHz) ---
        // 1. Divisors
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;}); finish_item(req); get_response(rsp);
        
        // 2. LCR
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);
        
        // 3. MCR (CRITICAL ADDITION)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // 4. FCR
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h06;}); finish_item(req); get_response(rsp);
        
        // 5. IER
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h01;}); finish_item(req); get_response(rsp);

        // --- SYNC DELAY ---
        #20000;

        // --- TRANSMIT ---
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:50]};}); finish_item(req); get_response(rsp);

        // --- POLLING LOOP ---
        for(i=0; i<100; i++) begin
            #100000;
            
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // FIX: Mask with 0x0F
            if((rsp.prdata & 32'h000F) == 4'h4) begin
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
            else if((rsp.prdata & 32'h000F) == 4'h6) begin
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
        end

        if(!data_received) `uvm_error("SEQ2", "Timed out waiting for data")
    endtask
endclass
//half_duplex
class seq3 extends base_seq;
`uvm_object_utils(seq3)
function new(string name="seq3");
super.new(name);
endfunction
task body;
int i;
bit  data_received=0;
req=uart_xtn::type_id::create("req");
//div-msb
start_item(req);
assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); 
finish_item(req);
get_response(rsp);
//div-lsb
start_item(req);
assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;});
finish_item(req);
get_response(rsp);
//normal-mode lcr
start_item(req);
assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;});
finish_item(req);
get_response(rsp);
//fcr
start_item(req);
assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h06;});
finish_item(req);
get_response(rsp);
//ier
start_item(req);
assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h01;});
finish_item(req);
get_response(rsp);
for(i=0;i<100;i++)
begin
#20000;
         start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);   
           

            // FIX: Mask with 0x0F
            if((rsp.prdata & 32'h000F) == 4'h4) begin
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
            else if((rsp.prdata & 32'h000F) == 4'h6) begin
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
        end

        if(!data_received) `uvm_error("SEQ2", "Timed out waiting for data")
    endtask
endclass
class seq4 extends base_seq;
`uvm_object_utils(seq4)
function new(string name="seq4");
super.new(name);
endfunction
task body;
req=uart_xtn::type_id::create("req");
//div-msb
start_item(req);
assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;});
finish_item(req);
get_response(rsp);
//div-lsb
start_item(req);
assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;});
finish_item(req);
get_response(rsp);
//normal-mode lcr
start_item(req);
assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;});
finish_item(req);
get_response(rsp);
//fcr
start_item(req);
assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h06;});
finish_item(req);
get_response(rsp);
//ier
start_item(req);
assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h01;});
finish_item(req);
get_response(rsp);
#20000;
//thr
start_item(req);
assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};});
finish_item(req);
get_response(rsp);
endtask
endclass
//loop_back
class seq5 extends base_seq;
`uvm_object_utils(seq5)
function new(string name="seq5");
super.new(name);
endfunction
task body;
int i;
bit data_received=0;
req=uart_xtn::type_id::create("req");
//div-msb
start_item(req);
assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;});
finish_item(req);
//div-lsb
start_item(req);
assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;});
finish_item(req);
//normal-mode lcr
start_item(req);
assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;});
finish_item(req);
//fcr
start_item(req);
assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h06;});
finish_item(req);
//ier
start_item(req);
assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h01;});
finish_item(req);
//mcr
start_item(req);
assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h10;});
finish_item(req);
#20000;
//thr
start_item(req);
assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};});
finish_item(req);

        for(i=0; i<100; i++) begin
            #100000;
            
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // FIX: Mask with 0x0F
                    if((rsp.prdata & 32'h000F) == 4'h4) begin
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
            else if((rsp.prdata & 32'h000F) == 4'h6) begin
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
        end

        if(!data_received) `uvm_error("SEQ2", "Timed out waiting for data")
endtask
endclass
class seq6 extends base_seq;
`uvm_object_utils(seq6)
function new(string name="seq6");
super.new(name);
endfunction
task body;
int i;
bit data_received=0;
req=uart_xtn::type_id::create("req");
//div-msb
start_item(req);
assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;});
finish_item(req);
//div-lsb
start_item(req);
assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;});
finish_item(req);
//normal-mode lcr
start_item(req);
assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;});
finish_item(req);
//fcr
start_item(req);
assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h06;});
finish_item(req);
//ier
start_item(req);
assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h01;});
finish_item(req);
//mcr
start_item(req);
assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h10;});
finish_item(req);
#20000;
//thr
start_item(req);
assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};});
finish_item(req);

        for(i=0; i<100; i++) begin
            #100000;
            
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // FIX: Mask with 0x0F
            if((rsp.prdata & 32'h000F) == 4'h4) begin
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
            else if((rsp.prdata & 32'h000F) == 4'h6) begin
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                data_received = 1;
                break;
            end
        end

        if(!data_received) `uvm_error("SEQ2", "Timed out waiting for data")
endtask
endclass
// ===============================================================================
// PARITY ERROR TEST (Odd Sender vs Even Receiver)
// ===============================================================================

// --- SEQ7 (Agent 0 - 100MHz): SENDS ODD PARITY ---
class seq7 extends base_seq;
    `uvm_object_utils(seq7)
    function new(string name="seq7"); super.new(name); endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // 1. CONFIGURATION
        // Divisors
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;}); finish_item(req); get_response(rsp);
        
        // LCR -> 8 bit, 1 stop, Parity Enable, ODD Parity (Bit 4 = 0)
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==8'b00001011;}); finish_item(req); get_response(rsp);

        // MCR -> Enable Interrupts (OUT2)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // FCR -> Enable & Reset FIFO
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h07;}); finish_item(req); get_response(rsp);
        
        // IER -> Enable Rx Data (Bit 0) and Line Status (Bit 2)
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h05;}); finish_item(req); get_response(rsp);

        // 2. SYNC DELAY
        #20000;

        // 3. TRANSMIT
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};}); finish_item(req); get_response(rsp);

        // 4. POLL FOR ERROR (Agent 0 acts as receiver for Full Duplex too)
        for(i=0; i<100; i++) begin
            #100000;
            
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // Check for Line Status Interrupt (0x6) - Expecting Parity Error
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ7", "Successfully detected Parity Error Interrupt (IIR=6)", UVM_LOW)
                // Read LSR to clear the error
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                error_detected = 1; 
                break;
            end
            // If we see Data Ready (0x4), it means the error wasn't caught?
            else if((rsp.prdata & 32'h0F) == 4'h4) begin
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                // Don't break yet, maybe the error comes next?
            end
        end
    endtask
endclass

// --- SEQ8 (Agent 1 - 50MHz): EXPECTS EVEN PARITY ---
class seq8 extends base_seq;
    `uvm_object_utils(seq8)
    function new(string name="seq8"); super.new(name); endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // 1. CONFIGURATION
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;}); finish_item(req); get_response(rsp);
        
        // LCR -> 8 bit, 2 stop, Parity Enable, EVEN Parity (Bit 4 = 1)
        // Value: 0001_1111 (0x1F)
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h1F;}); finish_item(req); get_response(rsp);

        // MCR
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // FCR
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h07;}); finish_item(req); get_response(rsp);
        
        // IER -> Enable Rx Data (Bit 0) and Line Status (Bit 2) = 0x05
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h05;}); finish_item(req); get_response(rsp);

        // 2. SYNC DELAY
        #20000;

        // 3. TRANSMIT
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};}); finish_item(req); get_response(rsp);

        // 4. POLL FOR ERROR
        for(i=0; i<100; i++) begin
            #100000;
            
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // EXPECTED: IIR should be 6 because Parity Error > Data Ready
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ8", "Successfully detected Parity Error Interrupt (IIR=6)", UVM_LOW)
                
                // Read LSR to see details (Bit 2 should be 1)
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                
                error_detected = 1;
                break;
            end
            else if((rsp.prdata & 32'h0F) == 4'h4) begin
                `uvm_warning("SEQ8", "Saw Data Ready (4) instead of Error (6). Reading data to clear...")
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
            end
        end
        
        if(!error_detected) `uvm_error("SEQ8", "Failed to detect Parity Error!")
    endtask
endclass
// ===============================================================================
// BREAK ERROR TEST (Both Agents Force TX Low -> Both Detect Break Error)
// ===============================================================================

class seq9 extends base_seq; // Agent 1 Config (50MHz) -> Sends Break
    `uvm_object_utils(seq9)
    function new(string name="seq9");
        super.new(name);
    endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        
        // Divisors (Div 27 for 50MHz)
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;}); finish_item(req); get_response(rsp);
        
        // LCR -> Set Bit 6 (Break Control) = 1
        // Value 8'b01000011 (0x43) forces TX pin Low
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==8'b01000011;}); finish_item(req); get_response(rsp);

        // MCR -> Enable Interrupts (OUT2)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // FCR -> Enable & Reset FIFO
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h07;}); finish_item(req); get_response(rsp);
        
        // IER -> Enable Rx Data (Bit 0) and Line Status (Bit 2) = 0x05
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h05;}); finish_item(req); get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. TRANSMIT (Forces Break condition on wire) ---
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};}); finish_item(req); get_response(rsp);

        // --- 4. POLL FOR BREAK ERROR (Agent 0 sends break back to us) ---
        for(i=0; i<100; i++) begin
            #100000;
            
            // Read IIR (Address 0x08)
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // Check for Receiver Line Status Interrupt (IIR = 0x6)
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ9", "Detected Receiver Line Status Interrupt (Break Error candidate)", UVM_LOW)
                
                // Read LSR (Address 0x14) to confirm Bit 4 (Break Interrupt)
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                
                // Bit 4 of LSR is Break Interrupt (BI)
                if(rsp.prdata[4] == 1) begin
                     `uvm_info("SEQ9", "CONFIRMED: LSR[4] Break Interrupt Detected!", UVM_LOW)
                     error_detected = 1;
                     break;
                end
            end
        end
        if(!error_detected) `uvm_error("SEQ9", "Timed out! Did not detect Break Error.")
    endtask
endclass

class seq10 extends base_seq; // Agent 0 Config (100MHz) -> Sends Break
    `uvm_object_utils(seq10)
    function new(string name="seq10");
        super.new(name);
    endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        
        // Divisors (Div 54 for 100MHz)
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;}); finish_item(req); get_response(rsp);
        
        // LCR -> Set Bit 6 (Break Control) = 1
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==8'b01000011;}); finish_item(req); get_response(rsp);

        // MCR
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // FCR
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==32'h0;}); finish_item(req); get_response(rsp);
        
        // IER -> Enable Rx Data (Bit 0) and Line Status (Bit 2) = 0x05
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h05;}); finish_item(req); get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. TRANSMIT ---
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};}); finish_item(req); get_response(rsp);

        // --- 4. POLL FOR BREAK ERROR ---
        for(i=0; i<100; i++) begin
            #100000;
            
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ10", "Detected Receiver Line Status Interrupt (Break Error candidate)", UVM_LOW)
                
                // Read LSR (Address 0x14)
                start_item(req); assert(req.randomize() with {paddr==32'h14;pwrite==0;}); finish_item(req); get_response(rsp);
                
                // Bit 4 is Break Interrupt
                if(rsp.prdata[4] == 1) begin
                     `uvm_info("SEQ10", "CONFIRMED: LSR[4] Break Interrupt Detected!", UVM_LOW)
                     error_detected = 1;
                     break;
                end
            end
        end
        if(!error_detected) `uvm_error("SEQ10", "Timed out! Did not detect Break Error.")
    endtask
endclass
class seq11 extends base_seq;
    `uvm_object_utils(seq11)
    
    function new(string name="seq11");
        super.new(name);
    endfunction
    
    task body;
        int i;
        bit error_detected = 0;
        req = uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        // Setup for 100MHz
        start_item(req); assert(req.randomize() with {paddr==32'h20; pwrite==1; pwdata==0;}); 
        finish_item(req); get_response(rsp);
        
        start_item(req); assert(req.randomize() with {paddr==32'h1c; pwrite==1; pwdata==54;}); 
        finish_item(req); get_response(rsp);
        
        // LCR (8-bit, 1 stop, no parity)
        start_item(req); assert(req.randomize() with {paddr==32'h0c; pwrite==1; pwdata==8'b00000011;}); 
        finish_item(req); get_response(rsp);
        
        // MCR (Enable OUT2/RTS/DTR for interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h10; pwrite==1; pwdata==8'b00001011;}); 
        finish_item(req); get_response(rsp);

        // FCR (Enable FIFO, Clear both FIFOs, 1-byte trigger level)
        start_item(req); assert(req.randomize() with {paddr==32'h08; pwrite==1; pwdata==8'b11000111;}); 
        finish_item(req); get_response(rsp);
        
        // IER (Enable Rx Data and Line Status interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h04; pwrite==1; pwdata==8'b00000101;}); 
        finish_item(req); get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. FILL THE FIFO TO CAUSE OVERRUN ---
        // Send more bytes than the FIFO can handle without reading
        repeat(17) begin  // 16-byte FIFO + 1 to cause overrun
            start_item(req); 
            assert(req.randomize() with {paddr==32'h0; pwrite==1; pwdata inside {[0:255]};}); 
            finish_item(req); 
            get_response(rsp);
            #1000;  // Small delay between transmissions
        end

        // --- 4. POLL FOR OVERRUN ERROR ---
        for(i = 0; i < 200; i++) begin  // Increased timeout
            #10000;  // 10us between checks
            
            // Read IIR
            start_item(req); 
            assert(req.randomize() with {paddr==32'h08; pwrite==0;}); 
            finish_item(req); 
            get_response(rsp);
  
            // Check for Line Status Interrupt (0x6)
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ11", "Line Status Interrupt (IIR=6) detected", UVM_LOW)
                
                // Read LSR to check for overrun error (bit 1)
                start_item(req); 
                assert(req.randomize() with {paddr==32'h14; pwrite==0;}); 
                finish_item(req); 
                get_response(rsp);
                
                // Check bit 1 (Overrun Error)
                if (rsp.prdata[1]) begin
                    `uvm_info("SEQ11", "Overrun Error detected in LSR", UVM_LOW)
                    error_detected = 1;
                    break;
                end
            end
        end

        if(!error_detected) 
            `uvm_error("SEQ11", "Timed out! Failed to detect Overrun Error.")
        else
            `uvm_info("SEQ11", "Overrun Error test passed successfully", UVM_LOW)
    endtask
endclass
class seq12 extends base_seq;
    `uvm_object_utils(seq12)
    
    function new(string name="seq12");
        super.new(name);
    endfunction
    
    task body;
        int i;
        bit error_detected = 0;
        req = uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        // Setup for 50MHz
        start_item(req); assert(req.randomize() with {paddr==32'h20; pwrite==1; pwdata==0;}); 
        finish_item(req); get_response(rsp);
        
        start_item(req); assert(req.randomize() with {paddr==32'h1c; pwrite==1; pwdata==27;}); 
        finish_item(req); get_response(rsp);
        
        // LCR (8-bit, 1 stop, no parity)
        start_item(req); assert(req.randomize() with {paddr==32'h0c; pwrite==1; pwdata==8'b00000011;}); 
        finish_item(req); get_response(rsp);
        
        // MCR (Enable OUT2/RTS/DTR for interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h10; pwrite==1; pwdata==8'b00001011;}); 
        finish_item(req); get_response(rsp);

        // FCR (Enable FIFO, Clear both FIFOs, 1-byte trigger level)
        start_item(req); assert(req.randomize() with {paddr==32'h08; pwrite==1; pwdata==8'b11000111;}); 
        finish_item(req); get_response(rsp);
        
        // IER (Enable Rx Data and Line Status interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h04; pwrite==1; pwdata==8'b00000101;}); 
        finish_item(req); get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. FILL THE FIFO TO CAUSE OVERRUN ---
        // Send more bytes than the FIFO can handle without reading
        repeat(17) begin  // 16-byte FIFO + 1 to cause overrun
            start_item(req); 
            assert(req.randomize() with {paddr==32'h0; pwrite==1; pwdata inside {[0:255]};}); 
            finish_item(req); 
            get_response(rsp);
            #1000;  // Small delay between transmissions
        end

        // --- 4. POLL FOR OVERRUN ERROR ---
        for(i = 0; i < 200; i++) begin  // Increased timeout
            #10000;  // 10us between checks
            
            // Read IIR
            start_item(req); 
            assert(req.randomize() with {paddr==32'h08; pwrite==0;}); 
            finish_item(req); 
            get_response(rsp);
  
            // Check for Line Status Interrupt (0x6)
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ12", "Line Status Interrupt (IIR=6) detected", UVM_LOW)
                
                // Read LSR to check for overrun error (bit 1)
                start_item(req); 
                assert(req.randomize() with {paddr==32'h14; pwrite==0;}); 
                finish_item(req); 
                get_response(rsp);
                
                // Check bit 1 (Overrun Error)
                if (rsp.prdata[1]) begin
                    `uvm_info("SEQ12", "Overrun Error detected in LSR", UVM_LOW)
                    error_detected = 1;
                    break;
                end
            end
        end

        if(!error_detected) 
            `uvm_error("SEQ12", "Timed out! Failed to detect Overrun Error.")
        else
            `uvm_info("SEQ12", "Overrun Error test passed successfully", UVM_LOW)
    endtask
endclass
// ===============================================================================
// FRAMING ERROR TEST (Baud Rate Mismatch)
// ===============================================================================

class seq13 extends base_seq;
    `uvm_object_utils(seq13)
    
    function new(string name="seq13");
        super.new(name);
    endfunction
    
    task body;
        int i;
        bit error_detected = 0;
        req = uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        // Setup for 100MHz (115200 baud)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h20; pwrite==1; pwdata==0;}); 
        finish_item(req); 
        get_response(rsp);
        
        start_item(req); 
        assert(req.randomize() with {paddr==32'h1c; pwrite==1; pwdata==54;}); 
        finish_item(req); 
        get_response(rsp);
        
        // LCR (8-bit, 1 stop, no parity)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h0c; pwrite==1; pwdata==8'b00000011;}); 
        finish_item(req); 
        get_response(rsp);
        
        // MCR (Enable OUT2/RTS/DTR for interrupts)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h10; pwrite==1; pwdata==8'b00001011;}); 
        finish_item(req); 
        get_response(rsp);

        // FCR (Enable FIFO, Clear both FIFOs)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h08; pwrite==1; pwdata==8'b00000111;}); 
        finish_item(req); 
        get_response(rsp);
        
        // IER (Enable Line Status interrupts)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h04; pwrite==1; pwdata==8'b00000100;}); 
        finish_item(req); 
        get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. TRANSMIT ---
        // Send multiple bytes to ensure framing error
        repeat(5) begin
            start_item(req); 
            assert(req.randomize() with {paddr==32'h0; pwrite==1; pwdata inside {[0:255]};}); 
            finish_item(req); 
            get_response(rsp);
            #1000;  // Small delay between bytes
        end

        // --- 4. POLL FOR FRAMING ERROR ---
        for(i = 0; i < 200; i++) begin  // Increased timeout
            #10000;  // 10us between checks
            
            // Read IIR
            start_item(req); 
            assert(req.randomize() with {paddr==32'h08; pwrite==0;}); 
            finish_item(req); 
            get_response(rsp);
  
            // Check for Line Status Interrupt (0x6)
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ13", "Line Status Interrupt (IIR=6) detected", UVM_LOW)
                
                // Read LSR to check for framing error (bit 3)
                start_item(req); 
                assert(req.randomize() with {paddr==32'h14; pwrite==0;}); 
                finish_item(req); 
                get_response(rsp);
                
                // Check bit 3 (Framing Error)
                if (rsp.prdata[3]) begin
                    `uvm_info("SEQ13", "Framing Error detected in LSR", UVM_LOW)
                    error_detected = 1;
                    break;
                end
            end
        end

        if(!error_detected) 
            `uvm_error("SEQ13", "Timed out! Failed to detect Framing Error.")
        else
            `uvm_info("SEQ13", "Framing Error test passed successfully", UVM_LOW)
    endtask
endclass

class seq14 extends base_seq;
    `uvm_object_utils(seq14)
    
    function new(string name="seq14");
        super.new(name);
    endfunction
    
    task body;
        int i;
        bit error_detected = 0;
        req = uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        // Setup for 50MHz with INTENTIONALLY WRONG BAUD RATE
        // Correct divisor for 115200 is 27, but we use 13 to cause framing error
        start_item(req); 
        assert(req.randomize() with {paddr==32'h20; pwrite==1; pwdata==0;}); 
        finish_item(req); 
        get_response(rsp);
        
        start_item(req); 
        assert(req.randomize() with {paddr==32'h1c; pwrite==1; pwdata==13;}); // Wrong baud rate
        finish_item(req); 
        get_response(rsp);
        
        // LCR (8-bit, 1 stop, no parity)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h0c; pwrite==1; pwdata==8'b00000011;}); 
        finish_item(req); 
        get_response(rsp);
        
        // MCR (Enable OUT2/RTS/DTR for interrupts)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h10; pwrite==1; pwdata==8'b00001011;}); 
        finish_item(req); 
        get_response(rsp);

        // FCR (Enable FIFO, Clear both FIFOs)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h08; pwrite==1; pwdata==8'b00000111;}); 
        finish_item(req); 
        get_response(rsp);
        
        // IER (Enable Line Status interrupts)
        start_item(req); 
        assert(req.randomize() with {paddr==32'h04; pwrite==1; pwdata==8'b00000100;}); 
        finish_item(req); 
        get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. POLL FOR FRAMING ERROR ---
        for(i = 0; i < 200; i++) begin  // Increased timeout
            #10000;  // 10us between checks
            
            // Read IIR
            start_item(req); 
            assert(req.randomize() with {paddr==32'h08; pwrite==0;}); 
            finish_item(req); 
            get_response(rsp);
  
            // Check for Line Status Interrupt (0x6)
            if((rsp.prdata & 32'h0F) == 4'h6) begin
                `uvm_info("SEQ14", "Line Status Interrupt (IIR=6) detected", UVM_LOW)
                
                // Read LSR to check for framing error (bit 3)
                start_item(req); 
                assert(req.randomize() with {paddr==32'h14; pwrite==0;}); 
                finish_item(req); 
                get_response(rsp);
                
                // Check bit 3 (Framing Error)
                if (rsp.prdata[3]) begin
                    `uvm_info("SEQ14", "Framing Error detected in LSR", UVM_LOW)
                    error_detected = 1;
                    break;
                end
            end
        end

        if(!error_detected) 
            `uvm_error("SEQ14", "Timed out! Failed to detect Framing Error.")
        else
            `uvm_info("SEQ14", "Framing Error test passed successfully", UVM_LOW)
    endtask
endclass
// ===============================================================================
// TEST CASE 8: THR EMPTY INTERRUPT TEST (Expect IIR = 2)
// ===============================================================================

class seq15 extends base_seq; // Agent 1 (50MHz)
    `uvm_object_utils(seq15)
    function new(string name="seq15"); super.new(name); endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        // Divisors (Div 27)
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;}); finish_item(req); get_response(rsp);
        
        // LCR (8-bit, 1 stop)
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);
        
        // FCR (0xC6 - FIFO Disabled, Reset)
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==8'hC6;}); finish_item(req); get_response(rsp);
        
        // MCR (CRITICAL: Enable Interrupts via OUT2)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // IER (Enable THRE Interrupt - Bit 1) -> 0x02
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h02;}); finish_item(req); get_response(rsp);

        // --- 2. POLL FOR THRE INTERRUPT ---
        // Since THR is already empty, this should happen immediately.
        #1000; 
        for(i=0; i<100; i++) begin
            #1000;
            
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // CHECK FOR IIR = 2 (Transmitter Empty)
            if((rsp.prdata & 32'h0F) == 4'h2) begin
                `uvm_info("SEQ15", "SUCCESS: THRE Interrupt (IIR=2) Detected!", UVM_LOW)
                error_detected = 1;
                // Reading IIR clears the THRE interrupt (Source: Datasheet Page 8)
                break;
            end
        end

        if(!error_detected) `uvm_error("SEQ15", "Timed out! THRE Interrupt (IIR=2) never triggered.")
    endtask
endclass

class seq16 extends base_seq; // Agent 0 (100MHz)
    `uvm_object_utils(seq16)
    function new(string name="seq16"); super.new(name); endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION ---
        // Divisors (Div 54)
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;}); finish_item(req); get_response(rsp);
        
        // LCR
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);
        
        // FCR
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==8'hC6;}); finish_item(req); get_response(rsp);
        
        // MCR (Enable Interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // IER (Enable THRE Interrupt) -> 0x02
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==32'h02;}); finish_item(req); get_response(rsp);

        // --- 2. POLL FOR THRE INTERRUPT ---
        #1000;
        for(i=0; i<100; i++) begin
            #1000;
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // CHECK FOR IIR = 2
            if((rsp.prdata & 32'h0F) == 4'h2) begin
                `uvm_info("SEQ16", "SUCCESS: THRE Interrupt (IIR=2) Detected!", UVM_LOW)
                error_detected = 1;
                break;
            end
        end

        if(!error_detected) `uvm_error("SEQ16", "Timed out! THRE Interrupt (IIR=2) never triggered.")
    endtask
endclass
// ===============================================================================
// TEST CASE 9: TIMEOUT ERROR TEST (Expect IIR = 0xC)
// ===============================================================================

class seq17 extends base_seq; // Agent 0 (Sender)
    `uvm_object_utils(seq17)
    function new(string name="seq17"); super.new(name); endfunction

    task body;
        req=uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION (From PDF Testcase 9, Seq 1) ---
        // Divisor MSB: 0x00
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        // Divisor LSB: 0x36 (54)
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==54;}); finish_item(req); get_response(rsp);
        
        // LCR: 8'b00001011 (0x0B) -> 8 bit, 1 stop, Parity Enabled (Odd), Stick Parity Disabled 
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==8'h0B;}); finish_item(req); get_response(rsp);
        
        // FCR: 8'b10000110 (0x86) -> FIFO Enabled (Bit0=0?? PDF says 0x86, which disables FIFO. 
        // BUT Timeout needs FIFO. Assuming typo in PDF or intent to enable. 
        // If we follow PDF strictly (0x86), FIFO is disabled. 
        // Let's use 0x87 (FIFO Enabled) to actually test FIFO timeout logic).
        // Using 0x87 based on standard 16550 timeout logic requirements.
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==8'h87;}); finish_item(req); get_response(rsp);
        
        // IER: 0x00 (PDF says 0x00? Row 9 col 8 says 8b00000000 for Agent 0) 
        // Sender doesn't need interrupts enabled to send.
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==8'h00;}); finish_item(req); get_response(rsp);
        
        // MCR: 0x03 (Enable OUT2 for interrupts generally, though IER is 0 here)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // --- 2. TRANSMIT SHORT BURST ---
        // Send fewer bytes than trigger level (e.g. 17 mentioned in PDF is for Overrun, here we send a few)
        // PDF Row 9 says "repeat(17)". Sending 17 will fill FIFO. 
        // To force timeout on the RECEIVER side, we send data and STOP.
        #20000;
        repeat(5) begin 
            start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};}); finish_item(req); 
            get_response(rsp);
        end

        // Sender is done. Receiver checks for timeout.
    endtask
endclass

class seq18 extends base_seq; // Agent 1 (Receiver)
    `uvm_object_utils(seq18)
    function new(string name="seq18"); super.new(name); endfunction

    task body;
        int i;
        bit error_detected = 0;
        req=uart_xtn::type_id::create("req");

        // --- 1. CONFIGURATION (From PDF Testcase 9, Seq 2) ---
        // Divisor MSB: 0x00
        start_item(req); assert(req.randomize() with {paddr==32'h20;pwrite==1;pwdata==0;}); finish_item(req); get_response(rsp);
        // Divisor LSB: 0x1B (27)
        start_item(req); assert(req.randomize() with {paddr==32'h1c;pwrite==1;pwdata==27;}); finish_item(req); get_response(rsp);
        
        // LCR: 0x0B (Same as sender) 
        start_item(req); assert(req.randomize() with {paddr==32'h0c;pwrite==1;pwdata==8'h0B;}); finish_item(req); get_response(rsp);
        
        // FCR: 8'b11000110 (0xC6) -> PDF value. 
        // NOTE: For Timeout test to work, FIFO MUST BE ENABLED. 
        // 0xC6 disables it. We will use 0xC7 (Enable) to allow Timeout logic to function.
        start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==1;pwdata==8'hC7;}); finish_item(req); get_response(rsp);
        
        // IER: 0x01 (Enable Received Data Available Interrupt) 
        // This enables both "Data Ready" (0x4) and "Timeout" (0xC) interrupts.
        start_item(req); assert(req.randomize() with {paddr==32'h04;pwrite==1;pwdata==8'h01;}); finish_item(req); get_response(rsp);
        
        // MCR: 0x03 (Enable Interrupts)
        start_item(req); assert(req.randomize() with {paddr==32'h10;pwrite==1;pwdata==32'h03;}); finish_item(req); get_response(rsp);

        // --- 2. SYNC DELAY ---
        #20000;

        // --- 3. DUMMY TRANSMIT (Required by protocol handshake) ---
        // Just keeping the bus busy/synced, data doesn't matter for Rx test.
        start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==1;pwdata inside{[0:255]};}); finish_item(req); 
        get_response(rsp);

        // --- 4. POLL FOR TIMEOUT INTERRUPT (0xC) ---
        // We wait long enough for the "4 character delay" logic to trigger.
        for(i=0; i<100; i++) begin
            #100000; // Long delay to ensure timeout period passes
            
            // Read IIR
            start_item(req); assert(req.randomize() with {paddr==32'h08;pwrite==0;}); finish_item(req); 
            get_response(rsp);

            // Check for Timeout Interrupt (IIR = 0xC) 
            if((rsp.prdata & 32'h0F) == 4'hC) begin
                `uvm_info("SEQ18", "SUCCESS: Timeout Interrupt (IIR=0xC) Detected!", UVM_LOW)
                
                // Clear interrupt by reading RBR 
                start_item(req); assert(req.randomize() with {paddr==32'h0;pwrite==0;}); finish_item(req); get_response(rsp);
                
                error_detected = 1;
                break;
            end
            // Note: We might see 0x4 (Data Ready) first if trigger level is reached, 
            // but for a few bytes we expect 0xC.
        end

        if(!error_detected) `uvm_error("SEQ18", "Timed out! Timeout Interrupt (0xC) never triggered.")
    endtask
endclass