interface uart_if(input bit clk);

	logic presetn;
	logic [31:0] paddr;
	bit psel;
	bit pwrite;
	bit penable;
	logic [31:0] pwdata;
	logic [31:0] prdata;
	logic pready;
	logic pslverr;
	bit IRQ;
	logic TXD;
	logic RXD;
	logic baud_o;
	
	clocking drv_cb @(posedge clk);
		default input #1 output #1;
		input presetn;
		output paddr;
		output psel;
		output pwrite;
		output penable;
		output pwdata;
		input pready;
		input pslverr;
		input prdata;
		input IRQ;
		input baud_o;
		output RXD;
	endclocking

	clocking mon_cb @(posedge clk);
		default input #1 output #1;
		input presetn;
		input paddr;
		input psel;
		input pwrite;
		input penable;
		input pwdata;
		input pready;
		input pslverr;
		input prdata;
		input TXD;
		input baud_o;
		input IRQ;
	endclocking

	modport DRV_MP(clocking drv_cb);
	modport MON_MP(clocking mon_cb);

endinterface
