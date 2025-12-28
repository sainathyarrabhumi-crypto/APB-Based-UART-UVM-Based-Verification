package uart_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh";
`include "uart_xtn.sv";
`include "agent_config.sv";
`include "uart_reg_lcr.sv";
`include "uart_reg_mcr.sv";
`include "uart_reg_ier.sv";
`include "uart_reg_fcr.sv";
`include "uart_reg_lsr.sv";
`include "uart_reg_iir.sv";
`include "uart_reg_dl1.sv";
`include "uart_reg_dl2.sv";
`include "uart_reg_block.sv";
`include "env_config.sv";
`include "uart_drv.sv";
`include "uart_mon.sv";
`include "uart_seqr.sv";
`include "uart_agent.sv";
`include "uart_seq.sv";
`include "uart_scoreboard.sv";
`include "uart_env.sv";
`include "uart_test.sv";
endpackage

