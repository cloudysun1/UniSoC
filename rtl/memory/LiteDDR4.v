/* Machine-generated using Migen */
module LiteDDR4(
	input awvalid,
	output awready,
	input [63:0] awaddr,
	input [1:0] awburst,
	input [7:0] awlen,
	input [2:0] awsize,
	input [19:0] awid,
	input wvalid,
	output reg wready,
	input wlast,
	input [255:0] wdata,
	input [31:0] wstrb,
	output bvalid,
	input bready,
	output [1:0] bresp,
	output [19:0] bid,
	input arvalid,
	output arready,
	input [63:0] araddr,
	input [1:0] arburst,
	input [7:0] arlen,
	input [2:0] arsize,
	input [19:0] arid,
	output rvalid,
	input rready,
	output rlast,
	output reg [1:0] rresp,
	output [255:0] rdata,
	output [19:0] rid,
	output [59:0] dfi_address,
	output [15:0] dfi_bank,
	output [3:0] dfi_cas_n,
	output [3:0] dfi_ras_n,
	output [3:0] dfi_we_n,
	output [3:0] dfi_cs_n,
	output [3:0] dfi_cke,
	output [3:0] dfi_odt,
	output [3:0] dfi_reset_n,
	output [511:0] dfi_wrdata,
	output [3:0] dfi_wrdata_en,
	output [63:0] dfi_wrdata_mask,
	output [3:0] dfi_rddata_en,
	input [511:0] dfi_rddata,
	input sys_clk,
	input sys_rst
);

wire ctrl_interface_bank0_valid;
wire ctrl_interface_bank0_ready;
wire ctrl_interface_bank0_we;
wire [21:0] ctrl_interface_bank0_addr;
wire ctrl_interface_bank0_lock;
wire ctrl_interface_bank0_wdata_ready;
wire ctrl_interface_bank0_rdata_valid;
wire ctrl_interface_bank1_valid;
wire ctrl_interface_bank1_ready;
wire ctrl_interface_bank1_we;
wire [21:0] ctrl_interface_bank1_addr;
wire ctrl_interface_bank1_lock;
wire ctrl_interface_bank1_wdata_ready;
wire ctrl_interface_bank1_rdata_valid;
wire ctrl_interface_bank2_valid;
wire ctrl_interface_bank2_ready;
wire ctrl_interface_bank2_we;
wire [21:0] ctrl_interface_bank2_addr;
wire ctrl_interface_bank2_lock;
wire ctrl_interface_bank2_wdata_ready;
wire ctrl_interface_bank2_rdata_valid;
wire ctrl_interface_bank3_valid;
wire ctrl_interface_bank3_ready;
wire ctrl_interface_bank3_we;
wire [21:0] ctrl_interface_bank3_addr;
wire ctrl_interface_bank3_lock;
wire ctrl_interface_bank3_wdata_ready;
wire ctrl_interface_bank3_rdata_valid;
wire ctrl_interface_bank4_valid;
wire ctrl_interface_bank4_ready;
wire ctrl_interface_bank4_we;
wire [21:0] ctrl_interface_bank4_addr;
wire ctrl_interface_bank4_lock;
wire ctrl_interface_bank4_wdata_ready;
wire ctrl_interface_bank4_rdata_valid;
wire ctrl_interface_bank5_valid;
wire ctrl_interface_bank5_ready;
wire ctrl_interface_bank5_we;
wire [21:0] ctrl_interface_bank5_addr;
wire ctrl_interface_bank5_lock;
wire ctrl_interface_bank5_wdata_ready;
wire ctrl_interface_bank5_rdata_valid;
wire ctrl_interface_bank6_valid;
wire ctrl_interface_bank6_ready;
wire ctrl_interface_bank6_we;
wire [21:0] ctrl_interface_bank6_addr;
wire ctrl_interface_bank6_lock;
wire ctrl_interface_bank6_wdata_ready;
wire ctrl_interface_bank6_rdata_valid;
wire ctrl_interface_bank7_valid;
wire ctrl_interface_bank7_ready;
wire ctrl_interface_bank7_we;
wire [21:0] ctrl_interface_bank7_addr;
wire ctrl_interface_bank7_lock;
wire ctrl_interface_bank7_wdata_ready;
wire ctrl_interface_bank7_rdata_valid;
wire ctrl_interface_bank8_valid;
wire ctrl_interface_bank8_ready;
wire ctrl_interface_bank8_we;
wire [21:0] ctrl_interface_bank8_addr;
wire ctrl_interface_bank8_lock;
wire ctrl_interface_bank8_wdata_ready;
wire ctrl_interface_bank8_rdata_valid;
wire ctrl_interface_bank9_valid;
wire ctrl_interface_bank9_ready;
wire ctrl_interface_bank9_we;
wire [21:0] ctrl_interface_bank9_addr;
wire ctrl_interface_bank9_lock;
wire ctrl_interface_bank9_wdata_ready;
wire ctrl_interface_bank9_rdata_valid;
wire ctrl_interface_bank10_valid;
wire ctrl_interface_bank10_ready;
wire ctrl_interface_bank10_we;
wire [21:0] ctrl_interface_bank10_addr;
wire ctrl_interface_bank10_lock;
wire ctrl_interface_bank10_wdata_ready;
wire ctrl_interface_bank10_rdata_valid;
wire ctrl_interface_bank11_valid;
wire ctrl_interface_bank11_ready;
wire ctrl_interface_bank11_we;
wire [21:0] ctrl_interface_bank11_addr;
wire ctrl_interface_bank11_lock;
wire ctrl_interface_bank11_wdata_ready;
wire ctrl_interface_bank11_rdata_valid;
wire ctrl_interface_bank12_valid;
wire ctrl_interface_bank12_ready;
wire ctrl_interface_bank12_we;
wire [21:0] ctrl_interface_bank12_addr;
wire ctrl_interface_bank12_lock;
wire ctrl_interface_bank12_wdata_ready;
wire ctrl_interface_bank12_rdata_valid;
wire ctrl_interface_bank13_valid;
wire ctrl_interface_bank13_ready;
wire ctrl_interface_bank13_we;
wire [21:0] ctrl_interface_bank13_addr;
wire ctrl_interface_bank13_lock;
wire ctrl_interface_bank13_wdata_ready;
wire ctrl_interface_bank13_rdata_valid;
wire ctrl_interface_bank14_valid;
wire ctrl_interface_bank14_ready;
wire ctrl_interface_bank14_we;
wire [21:0] ctrl_interface_bank14_addr;
wire ctrl_interface_bank14_lock;
wire ctrl_interface_bank14_wdata_ready;
wire ctrl_interface_bank14_rdata_valid;
wire ctrl_interface_bank15_valid;
wire ctrl_interface_bank15_ready;
wire ctrl_interface_bank15_we;
wire [21:0] ctrl_interface_bank15_addr;
wire ctrl_interface_bank15_lock;
wire ctrl_interface_bank15_wdata_ready;
wire ctrl_interface_bank15_rdata_valid;
wire [511:0] ctrl_interface_wdata;
wire [63:0] ctrl_interface_wdata_we;
wire [511:0] ctrl_interface_rdata;
wire [14:0] ctrl_dfi_p0_address;
wire [3:0] ctrl_dfi_p0_bank;
reg ctrl_dfi_p0_cas_n = 1'd1;
reg ctrl_dfi_p0_cs_n = 1'd1;
reg ctrl_dfi_p0_ras_n = 1'd1;
reg ctrl_dfi_p0_we_n = 1'd1;
wire ctrl_dfi_p0_cke;
wire ctrl_dfi_p0_odt;
wire ctrl_dfi_p0_reset_n;
wire [127:0] ctrl_dfi_p0_wrdata;
reg ctrl_dfi_p0_wrdata_en = 1'd0;
wire [15:0] ctrl_dfi_p0_wrdata_mask;
reg ctrl_dfi_p0_rddata_en = 1'd0;
wire [127:0] ctrl_dfi_p0_rddata;
wire [14:0] ctrl_dfi_p1_address;
wire [3:0] ctrl_dfi_p1_bank;
reg ctrl_dfi_p1_cas_n = 1'd1;
reg ctrl_dfi_p1_cs_n = 1'd1;
reg ctrl_dfi_p1_ras_n = 1'd1;
reg ctrl_dfi_p1_we_n = 1'd1;
wire ctrl_dfi_p1_cke;
wire ctrl_dfi_p1_odt;
wire ctrl_dfi_p1_reset_n;
wire [127:0] ctrl_dfi_p1_wrdata;
reg ctrl_dfi_p1_wrdata_en = 1'd0;
wire [15:0] ctrl_dfi_p1_wrdata_mask;
reg ctrl_dfi_p1_rddata_en = 1'd0;
wire [127:0] ctrl_dfi_p1_rddata;
wire [14:0] ctrl_dfi_p2_address;
wire [3:0] ctrl_dfi_p2_bank;
reg ctrl_dfi_p2_cas_n = 1'd1;
reg ctrl_dfi_p2_cs_n = 1'd1;
reg ctrl_dfi_p2_ras_n = 1'd1;
reg ctrl_dfi_p2_we_n = 1'd1;
wire ctrl_dfi_p2_cke;
wire ctrl_dfi_p2_odt;
wire ctrl_dfi_p2_reset_n;
wire [127:0] ctrl_dfi_p2_wrdata;
reg ctrl_dfi_p2_wrdata_en = 1'd0;
wire [15:0] ctrl_dfi_p2_wrdata_mask;
reg ctrl_dfi_p2_rddata_en = 1'd0;
wire [127:0] ctrl_dfi_p2_rddata;
wire [14:0] ctrl_dfi_p3_address;
wire [3:0] ctrl_dfi_p3_bank;
reg ctrl_dfi_p3_cas_n = 1'd1;
reg ctrl_dfi_p3_cs_n = 1'd1;
reg ctrl_dfi_p3_ras_n = 1'd1;
reg ctrl_dfi_p3_we_n = 1'd1;
wire ctrl_dfi_p3_cke;
wire ctrl_dfi_p3_odt;
wire ctrl_dfi_p3_reset_n;
wire [127:0] ctrl_dfi_p3_wrdata;
reg ctrl_dfi_p3_wrdata_en = 1'd0;
wire [15:0] ctrl_dfi_p3_wrdata_mask;
reg ctrl_dfi_p3_rddata_en = 1'd0;
wire [127:0] ctrl_dfi_p3_rddata;
reg ctrl_cmd_valid;
reg ctrl_cmd_ready;
reg ctrl_cmd_last;
reg [14:0] ctrl_cmd_payload_a = 15'd0;
reg [3:0] ctrl_cmd_payload_ba = 4'd0;
reg ctrl_cmd_payload_cas = 1'd0;
reg ctrl_cmd_payload_ras = 1'd0;
reg ctrl_cmd_payload_we = 1'd0;
reg ctrl_cmd_payload_is_read = 1'd0;
reg ctrl_cmd_payload_is_write = 1'd0;
wire ctrl_wants_refresh;
reg ctrl_wants_zqcs = 1'd0;
wire ctrl_timer_wait;
wire ctrl_timer_done0;
wire [10:0] ctrl_timer_count0;
wire ctrl_timer_done1;
reg [10:0] ctrl_timer_count1 = 11'd1562;
wire ctrl_postponer_req_i;
reg ctrl_postponer_req_o = 1'd0;
reg ctrl_postponer_count = 1'd0;
reg ctrl_sequencer_start0;
wire ctrl_sequencer_done0;
wire ctrl_sequencer_start1;
reg ctrl_sequencer_done1 = 1'd0;
reg [6:0] ctrl_sequencer_trigger = 7'd0;
reg ctrl_sequencer_count = 1'd0;
wire ctrl_zqcs_timer_wait;
wire ctrl_zqcs_timer_done0;
wire [27:0] ctrl_zqcs_timer_count0;
wire ctrl_zqcs_timer_done1;
reg [27:0] ctrl_zqcs_timer_count1 = 28'd199999999;
reg ctrl_zqcs_executer_start;
reg ctrl_zqcs_executer_done = 1'd0;
reg [5:0] ctrl_zqcs_executer_trigger = 6'd0;
wire ctrl_bankmachine0_req_valid;
wire ctrl_bankmachine0_req_ready;
wire ctrl_bankmachine0_req_we;
wire [21:0] ctrl_bankmachine0_req_addr;
wire ctrl_bankmachine0_req_lock;
reg ctrl_bankmachine0_req_wdata_ready;
reg ctrl_bankmachine0_req_rdata_valid;
wire ctrl_bankmachine0_refresh_req;
reg ctrl_bankmachine0_refresh_gnt;
reg ctrl_bankmachine0_cmd_valid;
reg ctrl_bankmachine0_cmd_ready;
reg [14:0] ctrl_bankmachine0_cmd_payload_a;
wire [3:0] ctrl_bankmachine0_cmd_payload_ba;
reg ctrl_bankmachine0_cmd_payload_cas;
reg ctrl_bankmachine0_cmd_payload_ras;
reg ctrl_bankmachine0_cmd_payload_we;
reg ctrl_bankmachine0_cmd_payload_is_cmd;
reg ctrl_bankmachine0_cmd_payload_is_read;
reg ctrl_bankmachine0_cmd_payload_is_write;
reg ctrl_bankmachine0_auto_precharge;
wire ctrl_bankmachine0_sink_valid;
wire ctrl_bankmachine0_sink_ready;
reg ctrl_bankmachine0_sink_first = 1'd0;
reg ctrl_bankmachine0_sink_last = 1'd0;
wire ctrl_bankmachine0_sink_payload_we;
wire [21:0] ctrl_bankmachine0_sink_payload_addr;
wire ctrl_bankmachine0_source_valid;
wire ctrl_bankmachine0_source_ready;
wire ctrl_bankmachine0_source_first;
wire ctrl_bankmachine0_source_last;
wire ctrl_bankmachine0_source_payload_we;
wire [21:0] ctrl_bankmachine0_source_payload_addr;
wire ctrl_bankmachine0_syncfifo0_we;
wire ctrl_bankmachine0_syncfifo0_writable;
wire ctrl_bankmachine0_syncfifo0_re;
wire ctrl_bankmachine0_syncfifo0_readable;
wire [24:0] ctrl_bankmachine0_syncfifo0_din;
wire [24:0] ctrl_bankmachine0_syncfifo0_dout;
reg [3:0] ctrl_bankmachine0_level = 4'd0;
reg ctrl_bankmachine0_replace = 1'd0;
reg [2:0] ctrl_bankmachine0_produce = 3'd0;
reg [2:0] ctrl_bankmachine0_consume = 3'd0;
reg [2:0] ctrl_bankmachine0_wrport_adr;
wire ctrl_bankmachine0_wrport_we;
wire [24:0] ctrl_bankmachine0_wrport_dat_w;
wire ctrl_bankmachine0_do_read;
wire [2:0] ctrl_bankmachine0_rdport_adr;
wire [24:0] ctrl_bankmachine0_rdport_dat_r;
wire ctrl_bankmachine0_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine0_fifo_in_payload_addr;
wire ctrl_bankmachine0_fifo_in_first;
wire ctrl_bankmachine0_fifo_in_last;
wire ctrl_bankmachine0_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine0_fifo_out_payload_addr;
wire ctrl_bankmachine0_fifo_out_first;
wire ctrl_bankmachine0_fifo_out_last;
wire ctrl_bankmachine0_sink_sink_valid;
wire ctrl_bankmachine0_sink_sink_ready;
wire ctrl_bankmachine0_sink_sink_first;
wire ctrl_bankmachine0_sink_sink_last;
wire ctrl_bankmachine0_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine0_sink_sink_payload_addr;
wire ctrl_bankmachine0_source_source_valid;
wire ctrl_bankmachine0_source_source_ready;
wire ctrl_bankmachine0_source_source_first;
wire ctrl_bankmachine0_source_source_last;
wire ctrl_bankmachine0_source_source_payload_we;
wire [21:0] ctrl_bankmachine0_source_source_payload_addr;
wire ctrl_bankmachine0_pipe_valid_sink_valid;
wire ctrl_bankmachine0_pipe_valid_sink_ready;
wire ctrl_bankmachine0_pipe_valid_sink_first;
wire ctrl_bankmachine0_pipe_valid_sink_last;
wire ctrl_bankmachine0_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine0_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine0_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine0_pipe_valid_source_ready;
reg ctrl_bankmachine0_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine0_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine0_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine0_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine0_row = 15'd0;
reg ctrl_bankmachine0_row_opened = 1'd0;
wire ctrl_bankmachine0_row_hit;
reg ctrl_bankmachine0_row_open;
reg ctrl_bankmachine0_row_close;
reg ctrl_bankmachine0_row_col_n_addr_sel;
wire ctrl_bankmachine0_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine0_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine0_twtpcon_count = 4'd0;
wire ctrl_bankmachine0_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine0_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine0_trccon_count = 4'd0;
wire ctrl_bankmachine0_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine0_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine0_trascon_count = 3'd0;
wire ctrl_bankmachine0_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine0_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine0_trtpcon_count = 2'd0;
wire ctrl_bankmachine1_req_valid;
wire ctrl_bankmachine1_req_ready;
wire ctrl_bankmachine1_req_we;
wire [21:0] ctrl_bankmachine1_req_addr;
wire ctrl_bankmachine1_req_lock;
reg ctrl_bankmachine1_req_wdata_ready;
reg ctrl_bankmachine1_req_rdata_valid;
wire ctrl_bankmachine1_refresh_req;
reg ctrl_bankmachine1_refresh_gnt;
reg ctrl_bankmachine1_cmd_valid;
reg ctrl_bankmachine1_cmd_ready;
reg [14:0] ctrl_bankmachine1_cmd_payload_a;
wire [3:0] ctrl_bankmachine1_cmd_payload_ba;
reg ctrl_bankmachine1_cmd_payload_cas;
reg ctrl_bankmachine1_cmd_payload_ras;
reg ctrl_bankmachine1_cmd_payload_we;
reg ctrl_bankmachine1_cmd_payload_is_cmd;
reg ctrl_bankmachine1_cmd_payload_is_read;
reg ctrl_bankmachine1_cmd_payload_is_write;
reg ctrl_bankmachine1_auto_precharge;
wire ctrl_bankmachine1_sink_valid;
wire ctrl_bankmachine1_sink_ready;
reg ctrl_bankmachine1_sink_first = 1'd0;
reg ctrl_bankmachine1_sink_last = 1'd0;
wire ctrl_bankmachine1_sink_payload_we;
wire [21:0] ctrl_bankmachine1_sink_payload_addr;
wire ctrl_bankmachine1_source_valid;
wire ctrl_bankmachine1_source_ready;
wire ctrl_bankmachine1_source_first;
wire ctrl_bankmachine1_source_last;
wire ctrl_bankmachine1_source_payload_we;
wire [21:0] ctrl_bankmachine1_source_payload_addr;
wire ctrl_bankmachine1_syncfifo1_we;
wire ctrl_bankmachine1_syncfifo1_writable;
wire ctrl_bankmachine1_syncfifo1_re;
wire ctrl_bankmachine1_syncfifo1_readable;
wire [24:0] ctrl_bankmachine1_syncfifo1_din;
wire [24:0] ctrl_bankmachine1_syncfifo1_dout;
reg [3:0] ctrl_bankmachine1_level = 4'd0;
reg ctrl_bankmachine1_replace = 1'd0;
reg [2:0] ctrl_bankmachine1_produce = 3'd0;
reg [2:0] ctrl_bankmachine1_consume = 3'd0;
reg [2:0] ctrl_bankmachine1_wrport_adr;
wire ctrl_bankmachine1_wrport_we;
wire [24:0] ctrl_bankmachine1_wrport_dat_w;
wire ctrl_bankmachine1_do_read;
wire [2:0] ctrl_bankmachine1_rdport_adr;
wire [24:0] ctrl_bankmachine1_rdport_dat_r;
wire ctrl_bankmachine1_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine1_fifo_in_payload_addr;
wire ctrl_bankmachine1_fifo_in_first;
wire ctrl_bankmachine1_fifo_in_last;
wire ctrl_bankmachine1_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine1_fifo_out_payload_addr;
wire ctrl_bankmachine1_fifo_out_first;
wire ctrl_bankmachine1_fifo_out_last;
wire ctrl_bankmachine1_sink_sink_valid;
wire ctrl_bankmachine1_sink_sink_ready;
wire ctrl_bankmachine1_sink_sink_first;
wire ctrl_bankmachine1_sink_sink_last;
wire ctrl_bankmachine1_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine1_sink_sink_payload_addr;
wire ctrl_bankmachine1_source_source_valid;
wire ctrl_bankmachine1_source_source_ready;
wire ctrl_bankmachine1_source_source_first;
wire ctrl_bankmachine1_source_source_last;
wire ctrl_bankmachine1_source_source_payload_we;
wire [21:0] ctrl_bankmachine1_source_source_payload_addr;
wire ctrl_bankmachine1_pipe_valid_sink_valid;
wire ctrl_bankmachine1_pipe_valid_sink_ready;
wire ctrl_bankmachine1_pipe_valid_sink_first;
wire ctrl_bankmachine1_pipe_valid_sink_last;
wire ctrl_bankmachine1_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine1_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine1_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine1_pipe_valid_source_ready;
reg ctrl_bankmachine1_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine1_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine1_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine1_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine1_row = 15'd0;
reg ctrl_bankmachine1_row_opened = 1'd0;
wire ctrl_bankmachine1_row_hit;
reg ctrl_bankmachine1_row_open;
reg ctrl_bankmachine1_row_close;
reg ctrl_bankmachine1_row_col_n_addr_sel;
wire ctrl_bankmachine1_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine1_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine1_twtpcon_count = 4'd0;
wire ctrl_bankmachine1_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine1_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine1_trccon_count = 4'd0;
wire ctrl_bankmachine1_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine1_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine1_trascon_count = 3'd0;
wire ctrl_bankmachine1_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine1_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine1_trtpcon_count = 2'd0;
wire ctrl_bankmachine2_req_valid;
wire ctrl_bankmachine2_req_ready;
wire ctrl_bankmachine2_req_we;
wire [21:0] ctrl_bankmachine2_req_addr;
wire ctrl_bankmachine2_req_lock;
reg ctrl_bankmachine2_req_wdata_ready;
reg ctrl_bankmachine2_req_rdata_valid;
wire ctrl_bankmachine2_refresh_req;
reg ctrl_bankmachine2_refresh_gnt;
reg ctrl_bankmachine2_cmd_valid;
reg ctrl_bankmachine2_cmd_ready;
reg [14:0] ctrl_bankmachine2_cmd_payload_a;
wire [3:0] ctrl_bankmachine2_cmd_payload_ba;
reg ctrl_bankmachine2_cmd_payload_cas;
reg ctrl_bankmachine2_cmd_payload_ras;
reg ctrl_bankmachine2_cmd_payload_we;
reg ctrl_bankmachine2_cmd_payload_is_cmd;
reg ctrl_bankmachine2_cmd_payload_is_read;
reg ctrl_bankmachine2_cmd_payload_is_write;
reg ctrl_bankmachine2_auto_precharge;
wire ctrl_bankmachine2_sink_valid;
wire ctrl_bankmachine2_sink_ready;
reg ctrl_bankmachine2_sink_first = 1'd0;
reg ctrl_bankmachine2_sink_last = 1'd0;
wire ctrl_bankmachine2_sink_payload_we;
wire [21:0] ctrl_bankmachine2_sink_payload_addr;
wire ctrl_bankmachine2_source_valid;
wire ctrl_bankmachine2_source_ready;
wire ctrl_bankmachine2_source_first;
wire ctrl_bankmachine2_source_last;
wire ctrl_bankmachine2_source_payload_we;
wire [21:0] ctrl_bankmachine2_source_payload_addr;
wire ctrl_bankmachine2_syncfifo2_we;
wire ctrl_bankmachine2_syncfifo2_writable;
wire ctrl_bankmachine2_syncfifo2_re;
wire ctrl_bankmachine2_syncfifo2_readable;
wire [24:0] ctrl_bankmachine2_syncfifo2_din;
wire [24:0] ctrl_bankmachine2_syncfifo2_dout;
reg [3:0] ctrl_bankmachine2_level = 4'd0;
reg ctrl_bankmachine2_replace = 1'd0;
reg [2:0] ctrl_bankmachine2_produce = 3'd0;
reg [2:0] ctrl_bankmachine2_consume = 3'd0;
reg [2:0] ctrl_bankmachine2_wrport_adr;
wire ctrl_bankmachine2_wrport_we;
wire [24:0] ctrl_bankmachine2_wrport_dat_w;
wire ctrl_bankmachine2_do_read;
wire [2:0] ctrl_bankmachine2_rdport_adr;
wire [24:0] ctrl_bankmachine2_rdport_dat_r;
wire ctrl_bankmachine2_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine2_fifo_in_payload_addr;
wire ctrl_bankmachine2_fifo_in_first;
wire ctrl_bankmachine2_fifo_in_last;
wire ctrl_bankmachine2_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine2_fifo_out_payload_addr;
wire ctrl_bankmachine2_fifo_out_first;
wire ctrl_bankmachine2_fifo_out_last;
wire ctrl_bankmachine2_sink_sink_valid;
wire ctrl_bankmachine2_sink_sink_ready;
wire ctrl_bankmachine2_sink_sink_first;
wire ctrl_bankmachine2_sink_sink_last;
wire ctrl_bankmachine2_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine2_sink_sink_payload_addr;
wire ctrl_bankmachine2_source_source_valid;
wire ctrl_bankmachine2_source_source_ready;
wire ctrl_bankmachine2_source_source_first;
wire ctrl_bankmachine2_source_source_last;
wire ctrl_bankmachine2_source_source_payload_we;
wire [21:0] ctrl_bankmachine2_source_source_payload_addr;
wire ctrl_bankmachine2_pipe_valid_sink_valid;
wire ctrl_bankmachine2_pipe_valid_sink_ready;
wire ctrl_bankmachine2_pipe_valid_sink_first;
wire ctrl_bankmachine2_pipe_valid_sink_last;
wire ctrl_bankmachine2_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine2_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine2_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine2_pipe_valid_source_ready;
reg ctrl_bankmachine2_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine2_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine2_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine2_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine2_row = 15'd0;
reg ctrl_bankmachine2_row_opened = 1'd0;
wire ctrl_bankmachine2_row_hit;
reg ctrl_bankmachine2_row_open;
reg ctrl_bankmachine2_row_close;
reg ctrl_bankmachine2_row_col_n_addr_sel;
wire ctrl_bankmachine2_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine2_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine2_twtpcon_count = 4'd0;
wire ctrl_bankmachine2_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine2_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine2_trccon_count = 4'd0;
wire ctrl_bankmachine2_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine2_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine2_trascon_count = 3'd0;
wire ctrl_bankmachine2_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine2_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine2_trtpcon_count = 2'd0;
wire ctrl_bankmachine3_req_valid;
wire ctrl_bankmachine3_req_ready;
wire ctrl_bankmachine3_req_we;
wire [21:0] ctrl_bankmachine3_req_addr;
wire ctrl_bankmachine3_req_lock;
reg ctrl_bankmachine3_req_wdata_ready;
reg ctrl_bankmachine3_req_rdata_valid;
wire ctrl_bankmachine3_refresh_req;
reg ctrl_bankmachine3_refresh_gnt;
reg ctrl_bankmachine3_cmd_valid;
reg ctrl_bankmachine3_cmd_ready;
reg [14:0] ctrl_bankmachine3_cmd_payload_a;
wire [3:0] ctrl_bankmachine3_cmd_payload_ba;
reg ctrl_bankmachine3_cmd_payload_cas;
reg ctrl_bankmachine3_cmd_payload_ras;
reg ctrl_bankmachine3_cmd_payload_we;
reg ctrl_bankmachine3_cmd_payload_is_cmd;
reg ctrl_bankmachine3_cmd_payload_is_read;
reg ctrl_bankmachine3_cmd_payload_is_write;
reg ctrl_bankmachine3_auto_precharge;
wire ctrl_bankmachine3_sink_valid;
wire ctrl_bankmachine3_sink_ready;
reg ctrl_bankmachine3_sink_first = 1'd0;
reg ctrl_bankmachine3_sink_last = 1'd0;
wire ctrl_bankmachine3_sink_payload_we;
wire [21:0] ctrl_bankmachine3_sink_payload_addr;
wire ctrl_bankmachine3_source_valid;
wire ctrl_bankmachine3_source_ready;
wire ctrl_bankmachine3_source_first;
wire ctrl_bankmachine3_source_last;
wire ctrl_bankmachine3_source_payload_we;
wire [21:0] ctrl_bankmachine3_source_payload_addr;
wire ctrl_bankmachine3_syncfifo3_we;
wire ctrl_bankmachine3_syncfifo3_writable;
wire ctrl_bankmachine3_syncfifo3_re;
wire ctrl_bankmachine3_syncfifo3_readable;
wire [24:0] ctrl_bankmachine3_syncfifo3_din;
wire [24:0] ctrl_bankmachine3_syncfifo3_dout;
reg [3:0] ctrl_bankmachine3_level = 4'd0;
reg ctrl_bankmachine3_replace = 1'd0;
reg [2:0] ctrl_bankmachine3_produce = 3'd0;
reg [2:0] ctrl_bankmachine3_consume = 3'd0;
reg [2:0] ctrl_bankmachine3_wrport_adr;
wire ctrl_bankmachine3_wrport_we;
wire [24:0] ctrl_bankmachine3_wrport_dat_w;
wire ctrl_bankmachine3_do_read;
wire [2:0] ctrl_bankmachine3_rdport_adr;
wire [24:0] ctrl_bankmachine3_rdport_dat_r;
wire ctrl_bankmachine3_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine3_fifo_in_payload_addr;
wire ctrl_bankmachine3_fifo_in_first;
wire ctrl_bankmachine3_fifo_in_last;
wire ctrl_bankmachine3_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine3_fifo_out_payload_addr;
wire ctrl_bankmachine3_fifo_out_first;
wire ctrl_bankmachine3_fifo_out_last;
wire ctrl_bankmachine3_sink_sink_valid;
wire ctrl_bankmachine3_sink_sink_ready;
wire ctrl_bankmachine3_sink_sink_first;
wire ctrl_bankmachine3_sink_sink_last;
wire ctrl_bankmachine3_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine3_sink_sink_payload_addr;
wire ctrl_bankmachine3_source_source_valid;
wire ctrl_bankmachine3_source_source_ready;
wire ctrl_bankmachine3_source_source_first;
wire ctrl_bankmachine3_source_source_last;
wire ctrl_bankmachine3_source_source_payload_we;
wire [21:0] ctrl_bankmachine3_source_source_payload_addr;
wire ctrl_bankmachine3_pipe_valid_sink_valid;
wire ctrl_bankmachine3_pipe_valid_sink_ready;
wire ctrl_bankmachine3_pipe_valid_sink_first;
wire ctrl_bankmachine3_pipe_valid_sink_last;
wire ctrl_bankmachine3_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine3_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine3_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine3_pipe_valid_source_ready;
reg ctrl_bankmachine3_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine3_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine3_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine3_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine3_row = 15'd0;
reg ctrl_bankmachine3_row_opened = 1'd0;
wire ctrl_bankmachine3_row_hit;
reg ctrl_bankmachine3_row_open;
reg ctrl_bankmachine3_row_close;
reg ctrl_bankmachine3_row_col_n_addr_sel;
wire ctrl_bankmachine3_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine3_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine3_twtpcon_count = 4'd0;
wire ctrl_bankmachine3_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine3_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine3_trccon_count = 4'd0;
wire ctrl_bankmachine3_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine3_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine3_trascon_count = 3'd0;
wire ctrl_bankmachine3_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine3_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine3_trtpcon_count = 2'd0;
wire ctrl_bankmachine4_req_valid;
wire ctrl_bankmachine4_req_ready;
wire ctrl_bankmachine4_req_we;
wire [21:0] ctrl_bankmachine4_req_addr;
wire ctrl_bankmachine4_req_lock;
reg ctrl_bankmachine4_req_wdata_ready;
reg ctrl_bankmachine4_req_rdata_valid;
wire ctrl_bankmachine4_refresh_req;
reg ctrl_bankmachine4_refresh_gnt;
reg ctrl_bankmachine4_cmd_valid;
reg ctrl_bankmachine4_cmd_ready;
reg [14:0] ctrl_bankmachine4_cmd_payload_a;
wire [3:0] ctrl_bankmachine4_cmd_payload_ba;
reg ctrl_bankmachine4_cmd_payload_cas;
reg ctrl_bankmachine4_cmd_payload_ras;
reg ctrl_bankmachine4_cmd_payload_we;
reg ctrl_bankmachine4_cmd_payload_is_cmd;
reg ctrl_bankmachine4_cmd_payload_is_read;
reg ctrl_bankmachine4_cmd_payload_is_write;
reg ctrl_bankmachine4_auto_precharge;
wire ctrl_bankmachine4_sink_valid;
wire ctrl_bankmachine4_sink_ready;
reg ctrl_bankmachine4_sink_first = 1'd0;
reg ctrl_bankmachine4_sink_last = 1'd0;
wire ctrl_bankmachine4_sink_payload_we;
wire [21:0] ctrl_bankmachine4_sink_payload_addr;
wire ctrl_bankmachine4_source_valid;
wire ctrl_bankmachine4_source_ready;
wire ctrl_bankmachine4_source_first;
wire ctrl_bankmachine4_source_last;
wire ctrl_bankmachine4_source_payload_we;
wire [21:0] ctrl_bankmachine4_source_payload_addr;
wire ctrl_bankmachine4_syncfifo4_we;
wire ctrl_bankmachine4_syncfifo4_writable;
wire ctrl_bankmachine4_syncfifo4_re;
wire ctrl_bankmachine4_syncfifo4_readable;
wire [24:0] ctrl_bankmachine4_syncfifo4_din;
wire [24:0] ctrl_bankmachine4_syncfifo4_dout;
reg [3:0] ctrl_bankmachine4_level = 4'd0;
reg ctrl_bankmachine4_replace = 1'd0;
reg [2:0] ctrl_bankmachine4_produce = 3'd0;
reg [2:0] ctrl_bankmachine4_consume = 3'd0;
reg [2:0] ctrl_bankmachine4_wrport_adr;
wire ctrl_bankmachine4_wrport_we;
wire [24:0] ctrl_bankmachine4_wrport_dat_w;
wire ctrl_bankmachine4_do_read;
wire [2:0] ctrl_bankmachine4_rdport_adr;
wire [24:0] ctrl_bankmachine4_rdport_dat_r;
wire ctrl_bankmachine4_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine4_fifo_in_payload_addr;
wire ctrl_bankmachine4_fifo_in_first;
wire ctrl_bankmachine4_fifo_in_last;
wire ctrl_bankmachine4_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine4_fifo_out_payload_addr;
wire ctrl_bankmachine4_fifo_out_first;
wire ctrl_bankmachine4_fifo_out_last;
wire ctrl_bankmachine4_sink_sink_valid;
wire ctrl_bankmachine4_sink_sink_ready;
wire ctrl_bankmachine4_sink_sink_first;
wire ctrl_bankmachine4_sink_sink_last;
wire ctrl_bankmachine4_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine4_sink_sink_payload_addr;
wire ctrl_bankmachine4_source_source_valid;
wire ctrl_bankmachine4_source_source_ready;
wire ctrl_bankmachine4_source_source_first;
wire ctrl_bankmachine4_source_source_last;
wire ctrl_bankmachine4_source_source_payload_we;
wire [21:0] ctrl_bankmachine4_source_source_payload_addr;
wire ctrl_bankmachine4_pipe_valid_sink_valid;
wire ctrl_bankmachine4_pipe_valid_sink_ready;
wire ctrl_bankmachine4_pipe_valid_sink_first;
wire ctrl_bankmachine4_pipe_valid_sink_last;
wire ctrl_bankmachine4_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine4_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine4_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine4_pipe_valid_source_ready;
reg ctrl_bankmachine4_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine4_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine4_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine4_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine4_row = 15'd0;
reg ctrl_bankmachine4_row_opened = 1'd0;
wire ctrl_bankmachine4_row_hit;
reg ctrl_bankmachine4_row_open;
reg ctrl_bankmachine4_row_close;
reg ctrl_bankmachine4_row_col_n_addr_sel;
wire ctrl_bankmachine4_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine4_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine4_twtpcon_count = 4'd0;
wire ctrl_bankmachine4_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine4_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine4_trccon_count = 4'd0;
wire ctrl_bankmachine4_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine4_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine4_trascon_count = 3'd0;
wire ctrl_bankmachine4_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine4_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine4_trtpcon_count = 2'd0;
wire ctrl_bankmachine5_req_valid;
wire ctrl_bankmachine5_req_ready;
wire ctrl_bankmachine5_req_we;
wire [21:0] ctrl_bankmachine5_req_addr;
wire ctrl_bankmachine5_req_lock;
reg ctrl_bankmachine5_req_wdata_ready;
reg ctrl_bankmachine5_req_rdata_valid;
wire ctrl_bankmachine5_refresh_req;
reg ctrl_bankmachine5_refresh_gnt;
reg ctrl_bankmachine5_cmd_valid;
reg ctrl_bankmachine5_cmd_ready;
reg [14:0] ctrl_bankmachine5_cmd_payload_a;
wire [3:0] ctrl_bankmachine5_cmd_payload_ba;
reg ctrl_bankmachine5_cmd_payload_cas;
reg ctrl_bankmachine5_cmd_payload_ras;
reg ctrl_bankmachine5_cmd_payload_we;
reg ctrl_bankmachine5_cmd_payload_is_cmd;
reg ctrl_bankmachine5_cmd_payload_is_read;
reg ctrl_bankmachine5_cmd_payload_is_write;
reg ctrl_bankmachine5_auto_precharge;
wire ctrl_bankmachine5_sink_valid;
wire ctrl_bankmachine5_sink_ready;
reg ctrl_bankmachine5_sink_first = 1'd0;
reg ctrl_bankmachine5_sink_last = 1'd0;
wire ctrl_bankmachine5_sink_payload_we;
wire [21:0] ctrl_bankmachine5_sink_payload_addr;
wire ctrl_bankmachine5_source_valid;
wire ctrl_bankmachine5_source_ready;
wire ctrl_bankmachine5_source_first;
wire ctrl_bankmachine5_source_last;
wire ctrl_bankmachine5_source_payload_we;
wire [21:0] ctrl_bankmachine5_source_payload_addr;
wire ctrl_bankmachine5_syncfifo5_we;
wire ctrl_bankmachine5_syncfifo5_writable;
wire ctrl_bankmachine5_syncfifo5_re;
wire ctrl_bankmachine5_syncfifo5_readable;
wire [24:0] ctrl_bankmachine5_syncfifo5_din;
wire [24:0] ctrl_bankmachine5_syncfifo5_dout;
reg [3:0] ctrl_bankmachine5_level = 4'd0;
reg ctrl_bankmachine5_replace = 1'd0;
reg [2:0] ctrl_bankmachine5_produce = 3'd0;
reg [2:0] ctrl_bankmachine5_consume = 3'd0;
reg [2:0] ctrl_bankmachine5_wrport_adr;
wire ctrl_bankmachine5_wrport_we;
wire [24:0] ctrl_bankmachine5_wrport_dat_w;
wire ctrl_bankmachine5_do_read;
wire [2:0] ctrl_bankmachine5_rdport_adr;
wire [24:0] ctrl_bankmachine5_rdport_dat_r;
wire ctrl_bankmachine5_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine5_fifo_in_payload_addr;
wire ctrl_bankmachine5_fifo_in_first;
wire ctrl_bankmachine5_fifo_in_last;
wire ctrl_bankmachine5_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine5_fifo_out_payload_addr;
wire ctrl_bankmachine5_fifo_out_first;
wire ctrl_bankmachine5_fifo_out_last;
wire ctrl_bankmachine5_sink_sink_valid;
wire ctrl_bankmachine5_sink_sink_ready;
wire ctrl_bankmachine5_sink_sink_first;
wire ctrl_bankmachine5_sink_sink_last;
wire ctrl_bankmachine5_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine5_sink_sink_payload_addr;
wire ctrl_bankmachine5_source_source_valid;
wire ctrl_bankmachine5_source_source_ready;
wire ctrl_bankmachine5_source_source_first;
wire ctrl_bankmachine5_source_source_last;
wire ctrl_bankmachine5_source_source_payload_we;
wire [21:0] ctrl_bankmachine5_source_source_payload_addr;
wire ctrl_bankmachine5_pipe_valid_sink_valid;
wire ctrl_bankmachine5_pipe_valid_sink_ready;
wire ctrl_bankmachine5_pipe_valid_sink_first;
wire ctrl_bankmachine5_pipe_valid_sink_last;
wire ctrl_bankmachine5_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine5_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine5_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine5_pipe_valid_source_ready;
reg ctrl_bankmachine5_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine5_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine5_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine5_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine5_row = 15'd0;
reg ctrl_bankmachine5_row_opened = 1'd0;
wire ctrl_bankmachine5_row_hit;
reg ctrl_bankmachine5_row_open;
reg ctrl_bankmachine5_row_close;
reg ctrl_bankmachine5_row_col_n_addr_sel;
wire ctrl_bankmachine5_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine5_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine5_twtpcon_count = 4'd0;
wire ctrl_bankmachine5_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine5_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine5_trccon_count = 4'd0;
wire ctrl_bankmachine5_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine5_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine5_trascon_count = 3'd0;
wire ctrl_bankmachine5_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine5_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine5_trtpcon_count = 2'd0;
wire ctrl_bankmachine6_req_valid;
wire ctrl_bankmachine6_req_ready;
wire ctrl_bankmachine6_req_we;
wire [21:0] ctrl_bankmachine6_req_addr;
wire ctrl_bankmachine6_req_lock;
reg ctrl_bankmachine6_req_wdata_ready;
reg ctrl_bankmachine6_req_rdata_valid;
wire ctrl_bankmachine6_refresh_req;
reg ctrl_bankmachine6_refresh_gnt;
reg ctrl_bankmachine6_cmd_valid;
reg ctrl_bankmachine6_cmd_ready;
reg [14:0] ctrl_bankmachine6_cmd_payload_a;
wire [3:0] ctrl_bankmachine6_cmd_payload_ba;
reg ctrl_bankmachine6_cmd_payload_cas;
reg ctrl_bankmachine6_cmd_payload_ras;
reg ctrl_bankmachine6_cmd_payload_we;
reg ctrl_bankmachine6_cmd_payload_is_cmd;
reg ctrl_bankmachine6_cmd_payload_is_read;
reg ctrl_bankmachine6_cmd_payload_is_write;
reg ctrl_bankmachine6_auto_precharge;
wire ctrl_bankmachine6_sink_valid;
wire ctrl_bankmachine6_sink_ready;
reg ctrl_bankmachine6_sink_first = 1'd0;
reg ctrl_bankmachine6_sink_last = 1'd0;
wire ctrl_bankmachine6_sink_payload_we;
wire [21:0] ctrl_bankmachine6_sink_payload_addr;
wire ctrl_bankmachine6_source_valid;
wire ctrl_bankmachine6_source_ready;
wire ctrl_bankmachine6_source_first;
wire ctrl_bankmachine6_source_last;
wire ctrl_bankmachine6_source_payload_we;
wire [21:0] ctrl_bankmachine6_source_payload_addr;
wire ctrl_bankmachine6_syncfifo6_we;
wire ctrl_bankmachine6_syncfifo6_writable;
wire ctrl_bankmachine6_syncfifo6_re;
wire ctrl_bankmachine6_syncfifo6_readable;
wire [24:0] ctrl_bankmachine6_syncfifo6_din;
wire [24:0] ctrl_bankmachine6_syncfifo6_dout;
reg [3:0] ctrl_bankmachine6_level = 4'd0;
reg ctrl_bankmachine6_replace = 1'd0;
reg [2:0] ctrl_bankmachine6_produce = 3'd0;
reg [2:0] ctrl_bankmachine6_consume = 3'd0;
reg [2:0] ctrl_bankmachine6_wrport_adr;
wire ctrl_bankmachine6_wrport_we;
wire [24:0] ctrl_bankmachine6_wrport_dat_w;
wire ctrl_bankmachine6_do_read;
wire [2:0] ctrl_bankmachine6_rdport_adr;
wire [24:0] ctrl_bankmachine6_rdport_dat_r;
wire ctrl_bankmachine6_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine6_fifo_in_payload_addr;
wire ctrl_bankmachine6_fifo_in_first;
wire ctrl_bankmachine6_fifo_in_last;
wire ctrl_bankmachine6_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine6_fifo_out_payload_addr;
wire ctrl_bankmachine6_fifo_out_first;
wire ctrl_bankmachine6_fifo_out_last;
wire ctrl_bankmachine6_sink_sink_valid;
wire ctrl_bankmachine6_sink_sink_ready;
wire ctrl_bankmachine6_sink_sink_first;
wire ctrl_bankmachine6_sink_sink_last;
wire ctrl_bankmachine6_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine6_sink_sink_payload_addr;
wire ctrl_bankmachine6_source_source_valid;
wire ctrl_bankmachine6_source_source_ready;
wire ctrl_bankmachine6_source_source_first;
wire ctrl_bankmachine6_source_source_last;
wire ctrl_bankmachine6_source_source_payload_we;
wire [21:0] ctrl_bankmachine6_source_source_payload_addr;
wire ctrl_bankmachine6_pipe_valid_sink_valid;
wire ctrl_bankmachine6_pipe_valid_sink_ready;
wire ctrl_bankmachine6_pipe_valid_sink_first;
wire ctrl_bankmachine6_pipe_valid_sink_last;
wire ctrl_bankmachine6_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine6_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine6_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine6_pipe_valid_source_ready;
reg ctrl_bankmachine6_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine6_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine6_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine6_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine6_row = 15'd0;
reg ctrl_bankmachine6_row_opened = 1'd0;
wire ctrl_bankmachine6_row_hit;
reg ctrl_bankmachine6_row_open;
reg ctrl_bankmachine6_row_close;
reg ctrl_bankmachine6_row_col_n_addr_sel;
wire ctrl_bankmachine6_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine6_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine6_twtpcon_count = 4'd0;
wire ctrl_bankmachine6_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine6_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine6_trccon_count = 4'd0;
wire ctrl_bankmachine6_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine6_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine6_trascon_count = 3'd0;
wire ctrl_bankmachine6_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine6_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine6_trtpcon_count = 2'd0;
wire ctrl_bankmachine7_req_valid;
wire ctrl_bankmachine7_req_ready;
wire ctrl_bankmachine7_req_we;
wire [21:0] ctrl_bankmachine7_req_addr;
wire ctrl_bankmachine7_req_lock;
reg ctrl_bankmachine7_req_wdata_ready;
reg ctrl_bankmachine7_req_rdata_valid;
wire ctrl_bankmachine7_refresh_req;
reg ctrl_bankmachine7_refresh_gnt;
reg ctrl_bankmachine7_cmd_valid;
reg ctrl_bankmachine7_cmd_ready;
reg [14:0] ctrl_bankmachine7_cmd_payload_a;
wire [3:0] ctrl_bankmachine7_cmd_payload_ba;
reg ctrl_bankmachine7_cmd_payload_cas;
reg ctrl_bankmachine7_cmd_payload_ras;
reg ctrl_bankmachine7_cmd_payload_we;
reg ctrl_bankmachine7_cmd_payload_is_cmd;
reg ctrl_bankmachine7_cmd_payload_is_read;
reg ctrl_bankmachine7_cmd_payload_is_write;
reg ctrl_bankmachine7_auto_precharge;
wire ctrl_bankmachine7_sink_valid;
wire ctrl_bankmachine7_sink_ready;
reg ctrl_bankmachine7_sink_first = 1'd0;
reg ctrl_bankmachine7_sink_last = 1'd0;
wire ctrl_bankmachine7_sink_payload_we;
wire [21:0] ctrl_bankmachine7_sink_payload_addr;
wire ctrl_bankmachine7_source_valid;
wire ctrl_bankmachine7_source_ready;
wire ctrl_bankmachine7_source_first;
wire ctrl_bankmachine7_source_last;
wire ctrl_bankmachine7_source_payload_we;
wire [21:0] ctrl_bankmachine7_source_payload_addr;
wire ctrl_bankmachine7_syncfifo7_we;
wire ctrl_bankmachine7_syncfifo7_writable;
wire ctrl_bankmachine7_syncfifo7_re;
wire ctrl_bankmachine7_syncfifo7_readable;
wire [24:0] ctrl_bankmachine7_syncfifo7_din;
wire [24:0] ctrl_bankmachine7_syncfifo7_dout;
reg [3:0] ctrl_bankmachine7_level = 4'd0;
reg ctrl_bankmachine7_replace = 1'd0;
reg [2:0] ctrl_bankmachine7_produce = 3'd0;
reg [2:0] ctrl_bankmachine7_consume = 3'd0;
reg [2:0] ctrl_bankmachine7_wrport_adr;
wire ctrl_bankmachine7_wrport_we;
wire [24:0] ctrl_bankmachine7_wrport_dat_w;
wire ctrl_bankmachine7_do_read;
wire [2:0] ctrl_bankmachine7_rdport_adr;
wire [24:0] ctrl_bankmachine7_rdport_dat_r;
wire ctrl_bankmachine7_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine7_fifo_in_payload_addr;
wire ctrl_bankmachine7_fifo_in_first;
wire ctrl_bankmachine7_fifo_in_last;
wire ctrl_bankmachine7_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine7_fifo_out_payload_addr;
wire ctrl_bankmachine7_fifo_out_first;
wire ctrl_bankmachine7_fifo_out_last;
wire ctrl_bankmachine7_sink_sink_valid;
wire ctrl_bankmachine7_sink_sink_ready;
wire ctrl_bankmachine7_sink_sink_first;
wire ctrl_bankmachine7_sink_sink_last;
wire ctrl_bankmachine7_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine7_sink_sink_payload_addr;
wire ctrl_bankmachine7_source_source_valid;
wire ctrl_bankmachine7_source_source_ready;
wire ctrl_bankmachine7_source_source_first;
wire ctrl_bankmachine7_source_source_last;
wire ctrl_bankmachine7_source_source_payload_we;
wire [21:0] ctrl_bankmachine7_source_source_payload_addr;
wire ctrl_bankmachine7_pipe_valid_sink_valid;
wire ctrl_bankmachine7_pipe_valid_sink_ready;
wire ctrl_bankmachine7_pipe_valid_sink_first;
wire ctrl_bankmachine7_pipe_valid_sink_last;
wire ctrl_bankmachine7_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine7_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine7_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine7_pipe_valid_source_ready;
reg ctrl_bankmachine7_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine7_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine7_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine7_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine7_row = 15'd0;
reg ctrl_bankmachine7_row_opened = 1'd0;
wire ctrl_bankmachine7_row_hit;
reg ctrl_bankmachine7_row_open;
reg ctrl_bankmachine7_row_close;
reg ctrl_bankmachine7_row_col_n_addr_sel;
wire ctrl_bankmachine7_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine7_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine7_twtpcon_count = 4'd0;
wire ctrl_bankmachine7_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine7_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine7_trccon_count = 4'd0;
wire ctrl_bankmachine7_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine7_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine7_trascon_count = 3'd0;
wire ctrl_bankmachine7_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine7_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine7_trtpcon_count = 2'd0;
wire ctrl_bankmachine8_req_valid;
wire ctrl_bankmachine8_req_ready;
wire ctrl_bankmachine8_req_we;
wire [21:0] ctrl_bankmachine8_req_addr;
wire ctrl_bankmachine8_req_lock;
reg ctrl_bankmachine8_req_wdata_ready;
reg ctrl_bankmachine8_req_rdata_valid;
wire ctrl_bankmachine8_refresh_req;
reg ctrl_bankmachine8_refresh_gnt;
reg ctrl_bankmachine8_cmd_valid;
reg ctrl_bankmachine8_cmd_ready;
reg [14:0] ctrl_bankmachine8_cmd_payload_a;
wire [3:0] ctrl_bankmachine8_cmd_payload_ba;
reg ctrl_bankmachine8_cmd_payload_cas;
reg ctrl_bankmachine8_cmd_payload_ras;
reg ctrl_bankmachine8_cmd_payload_we;
reg ctrl_bankmachine8_cmd_payload_is_cmd;
reg ctrl_bankmachine8_cmd_payload_is_read;
reg ctrl_bankmachine8_cmd_payload_is_write;
reg ctrl_bankmachine8_auto_precharge;
wire ctrl_bankmachine8_sink_valid;
wire ctrl_bankmachine8_sink_ready;
reg ctrl_bankmachine8_sink_first = 1'd0;
reg ctrl_bankmachine8_sink_last = 1'd0;
wire ctrl_bankmachine8_sink_payload_we;
wire [21:0] ctrl_bankmachine8_sink_payload_addr;
wire ctrl_bankmachine8_source_valid;
wire ctrl_bankmachine8_source_ready;
wire ctrl_bankmachine8_source_first;
wire ctrl_bankmachine8_source_last;
wire ctrl_bankmachine8_source_payload_we;
wire [21:0] ctrl_bankmachine8_source_payload_addr;
wire ctrl_bankmachine8_syncfifo8_we;
wire ctrl_bankmachine8_syncfifo8_writable;
wire ctrl_bankmachine8_syncfifo8_re;
wire ctrl_bankmachine8_syncfifo8_readable;
wire [24:0] ctrl_bankmachine8_syncfifo8_din;
wire [24:0] ctrl_bankmachine8_syncfifo8_dout;
reg [3:0] ctrl_bankmachine8_level = 4'd0;
reg ctrl_bankmachine8_replace = 1'd0;
reg [2:0] ctrl_bankmachine8_produce = 3'd0;
reg [2:0] ctrl_bankmachine8_consume = 3'd0;
reg [2:0] ctrl_bankmachine8_wrport_adr;
wire ctrl_bankmachine8_wrport_we;
wire [24:0] ctrl_bankmachine8_wrport_dat_w;
wire ctrl_bankmachine8_do_read;
wire [2:0] ctrl_bankmachine8_rdport_adr;
wire [24:0] ctrl_bankmachine8_rdport_dat_r;
wire ctrl_bankmachine8_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine8_fifo_in_payload_addr;
wire ctrl_bankmachine8_fifo_in_first;
wire ctrl_bankmachine8_fifo_in_last;
wire ctrl_bankmachine8_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine8_fifo_out_payload_addr;
wire ctrl_bankmachine8_fifo_out_first;
wire ctrl_bankmachine8_fifo_out_last;
wire ctrl_bankmachine8_sink_sink_valid;
wire ctrl_bankmachine8_sink_sink_ready;
wire ctrl_bankmachine8_sink_sink_first;
wire ctrl_bankmachine8_sink_sink_last;
wire ctrl_bankmachine8_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine8_sink_sink_payload_addr;
wire ctrl_bankmachine8_source_source_valid;
wire ctrl_bankmachine8_source_source_ready;
wire ctrl_bankmachine8_source_source_first;
wire ctrl_bankmachine8_source_source_last;
wire ctrl_bankmachine8_source_source_payload_we;
wire [21:0] ctrl_bankmachine8_source_source_payload_addr;
wire ctrl_bankmachine8_pipe_valid_sink_valid;
wire ctrl_bankmachine8_pipe_valid_sink_ready;
wire ctrl_bankmachine8_pipe_valid_sink_first;
wire ctrl_bankmachine8_pipe_valid_sink_last;
wire ctrl_bankmachine8_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine8_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine8_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine8_pipe_valid_source_ready;
reg ctrl_bankmachine8_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine8_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine8_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine8_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine8_row = 15'd0;
reg ctrl_bankmachine8_row_opened = 1'd0;
wire ctrl_bankmachine8_row_hit;
reg ctrl_bankmachine8_row_open;
reg ctrl_bankmachine8_row_close;
reg ctrl_bankmachine8_row_col_n_addr_sel;
wire ctrl_bankmachine8_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine8_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine8_twtpcon_count = 4'd0;
wire ctrl_bankmachine8_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine8_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine8_trccon_count = 4'd0;
wire ctrl_bankmachine8_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine8_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine8_trascon_count = 3'd0;
wire ctrl_bankmachine8_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine8_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine8_trtpcon_count = 2'd0;
wire ctrl_bankmachine9_req_valid;
wire ctrl_bankmachine9_req_ready;
wire ctrl_bankmachine9_req_we;
wire [21:0] ctrl_bankmachine9_req_addr;
wire ctrl_bankmachine9_req_lock;
reg ctrl_bankmachine9_req_wdata_ready;
reg ctrl_bankmachine9_req_rdata_valid;
wire ctrl_bankmachine9_refresh_req;
reg ctrl_bankmachine9_refresh_gnt;
reg ctrl_bankmachine9_cmd_valid;
reg ctrl_bankmachine9_cmd_ready;
reg [14:0] ctrl_bankmachine9_cmd_payload_a;
wire [3:0] ctrl_bankmachine9_cmd_payload_ba;
reg ctrl_bankmachine9_cmd_payload_cas;
reg ctrl_bankmachine9_cmd_payload_ras;
reg ctrl_bankmachine9_cmd_payload_we;
reg ctrl_bankmachine9_cmd_payload_is_cmd;
reg ctrl_bankmachine9_cmd_payload_is_read;
reg ctrl_bankmachine9_cmd_payload_is_write;
reg ctrl_bankmachine9_auto_precharge;
wire ctrl_bankmachine9_sink_valid;
wire ctrl_bankmachine9_sink_ready;
reg ctrl_bankmachine9_sink_first = 1'd0;
reg ctrl_bankmachine9_sink_last = 1'd0;
wire ctrl_bankmachine9_sink_payload_we;
wire [21:0] ctrl_bankmachine9_sink_payload_addr;
wire ctrl_bankmachine9_source_valid;
wire ctrl_bankmachine9_source_ready;
wire ctrl_bankmachine9_source_first;
wire ctrl_bankmachine9_source_last;
wire ctrl_bankmachine9_source_payload_we;
wire [21:0] ctrl_bankmachine9_source_payload_addr;
wire ctrl_bankmachine9_syncfifo9_we;
wire ctrl_bankmachine9_syncfifo9_writable;
wire ctrl_bankmachine9_syncfifo9_re;
wire ctrl_bankmachine9_syncfifo9_readable;
wire [24:0] ctrl_bankmachine9_syncfifo9_din;
wire [24:0] ctrl_bankmachine9_syncfifo9_dout;
reg [3:0] ctrl_bankmachine9_level = 4'd0;
reg ctrl_bankmachine9_replace = 1'd0;
reg [2:0] ctrl_bankmachine9_produce = 3'd0;
reg [2:0] ctrl_bankmachine9_consume = 3'd0;
reg [2:0] ctrl_bankmachine9_wrport_adr;
wire ctrl_bankmachine9_wrport_we;
wire [24:0] ctrl_bankmachine9_wrport_dat_w;
wire ctrl_bankmachine9_do_read;
wire [2:0] ctrl_bankmachine9_rdport_adr;
wire [24:0] ctrl_bankmachine9_rdport_dat_r;
wire ctrl_bankmachine9_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine9_fifo_in_payload_addr;
wire ctrl_bankmachine9_fifo_in_first;
wire ctrl_bankmachine9_fifo_in_last;
wire ctrl_bankmachine9_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine9_fifo_out_payload_addr;
wire ctrl_bankmachine9_fifo_out_first;
wire ctrl_bankmachine9_fifo_out_last;
wire ctrl_bankmachine9_sink_sink_valid;
wire ctrl_bankmachine9_sink_sink_ready;
wire ctrl_bankmachine9_sink_sink_first;
wire ctrl_bankmachine9_sink_sink_last;
wire ctrl_bankmachine9_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine9_sink_sink_payload_addr;
wire ctrl_bankmachine9_source_source_valid;
wire ctrl_bankmachine9_source_source_ready;
wire ctrl_bankmachine9_source_source_first;
wire ctrl_bankmachine9_source_source_last;
wire ctrl_bankmachine9_source_source_payload_we;
wire [21:0] ctrl_bankmachine9_source_source_payload_addr;
wire ctrl_bankmachine9_pipe_valid_sink_valid;
wire ctrl_bankmachine9_pipe_valid_sink_ready;
wire ctrl_bankmachine9_pipe_valid_sink_first;
wire ctrl_bankmachine9_pipe_valid_sink_last;
wire ctrl_bankmachine9_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine9_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine9_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine9_pipe_valid_source_ready;
reg ctrl_bankmachine9_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine9_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine9_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine9_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine9_row = 15'd0;
reg ctrl_bankmachine9_row_opened = 1'd0;
wire ctrl_bankmachine9_row_hit;
reg ctrl_bankmachine9_row_open;
reg ctrl_bankmachine9_row_close;
reg ctrl_bankmachine9_row_col_n_addr_sel;
wire ctrl_bankmachine9_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine9_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine9_twtpcon_count = 4'd0;
wire ctrl_bankmachine9_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine9_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine9_trccon_count = 4'd0;
wire ctrl_bankmachine9_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine9_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine9_trascon_count = 3'd0;
wire ctrl_bankmachine9_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine9_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine9_trtpcon_count = 2'd0;
wire ctrl_bankmachine10_req_valid;
wire ctrl_bankmachine10_req_ready;
wire ctrl_bankmachine10_req_we;
wire [21:0] ctrl_bankmachine10_req_addr;
wire ctrl_bankmachine10_req_lock;
reg ctrl_bankmachine10_req_wdata_ready;
reg ctrl_bankmachine10_req_rdata_valid;
wire ctrl_bankmachine10_refresh_req;
reg ctrl_bankmachine10_refresh_gnt;
reg ctrl_bankmachine10_cmd_valid;
reg ctrl_bankmachine10_cmd_ready;
reg [14:0] ctrl_bankmachine10_cmd_payload_a;
wire [3:0] ctrl_bankmachine10_cmd_payload_ba;
reg ctrl_bankmachine10_cmd_payload_cas;
reg ctrl_bankmachine10_cmd_payload_ras;
reg ctrl_bankmachine10_cmd_payload_we;
reg ctrl_bankmachine10_cmd_payload_is_cmd;
reg ctrl_bankmachine10_cmd_payload_is_read;
reg ctrl_bankmachine10_cmd_payload_is_write;
reg ctrl_bankmachine10_auto_precharge;
wire ctrl_bankmachine10_sink_valid;
wire ctrl_bankmachine10_sink_ready;
reg ctrl_bankmachine10_sink_first = 1'd0;
reg ctrl_bankmachine10_sink_last = 1'd0;
wire ctrl_bankmachine10_sink_payload_we;
wire [21:0] ctrl_bankmachine10_sink_payload_addr;
wire ctrl_bankmachine10_source_valid;
wire ctrl_bankmachine10_source_ready;
wire ctrl_bankmachine10_source_first;
wire ctrl_bankmachine10_source_last;
wire ctrl_bankmachine10_source_payload_we;
wire [21:0] ctrl_bankmachine10_source_payload_addr;
wire ctrl_bankmachine10_syncfifo10_we;
wire ctrl_bankmachine10_syncfifo10_writable;
wire ctrl_bankmachine10_syncfifo10_re;
wire ctrl_bankmachine10_syncfifo10_readable;
wire [24:0] ctrl_bankmachine10_syncfifo10_din;
wire [24:0] ctrl_bankmachine10_syncfifo10_dout;
reg [3:0] ctrl_bankmachine10_level = 4'd0;
reg ctrl_bankmachine10_replace = 1'd0;
reg [2:0] ctrl_bankmachine10_produce = 3'd0;
reg [2:0] ctrl_bankmachine10_consume = 3'd0;
reg [2:0] ctrl_bankmachine10_wrport_adr;
wire ctrl_bankmachine10_wrport_we;
wire [24:0] ctrl_bankmachine10_wrport_dat_w;
wire ctrl_bankmachine10_do_read;
wire [2:0] ctrl_bankmachine10_rdport_adr;
wire [24:0] ctrl_bankmachine10_rdport_dat_r;
wire ctrl_bankmachine10_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine10_fifo_in_payload_addr;
wire ctrl_bankmachine10_fifo_in_first;
wire ctrl_bankmachine10_fifo_in_last;
wire ctrl_bankmachine10_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine10_fifo_out_payload_addr;
wire ctrl_bankmachine10_fifo_out_first;
wire ctrl_bankmachine10_fifo_out_last;
wire ctrl_bankmachine10_sink_sink_valid;
wire ctrl_bankmachine10_sink_sink_ready;
wire ctrl_bankmachine10_sink_sink_first;
wire ctrl_bankmachine10_sink_sink_last;
wire ctrl_bankmachine10_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine10_sink_sink_payload_addr;
wire ctrl_bankmachine10_source_source_valid;
wire ctrl_bankmachine10_source_source_ready;
wire ctrl_bankmachine10_source_source_first;
wire ctrl_bankmachine10_source_source_last;
wire ctrl_bankmachine10_source_source_payload_we;
wire [21:0] ctrl_bankmachine10_source_source_payload_addr;
wire ctrl_bankmachine10_pipe_valid_sink_valid;
wire ctrl_bankmachine10_pipe_valid_sink_ready;
wire ctrl_bankmachine10_pipe_valid_sink_first;
wire ctrl_bankmachine10_pipe_valid_sink_last;
wire ctrl_bankmachine10_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine10_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine10_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine10_pipe_valid_source_ready;
reg ctrl_bankmachine10_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine10_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine10_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine10_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine10_row = 15'd0;
reg ctrl_bankmachine10_row_opened = 1'd0;
wire ctrl_bankmachine10_row_hit;
reg ctrl_bankmachine10_row_open;
reg ctrl_bankmachine10_row_close;
reg ctrl_bankmachine10_row_col_n_addr_sel;
wire ctrl_bankmachine10_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine10_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine10_twtpcon_count = 4'd0;
wire ctrl_bankmachine10_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine10_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine10_trccon_count = 4'd0;
wire ctrl_bankmachine10_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine10_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine10_trascon_count = 3'd0;
wire ctrl_bankmachine10_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine10_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine10_trtpcon_count = 2'd0;
wire ctrl_bankmachine11_req_valid;
wire ctrl_bankmachine11_req_ready;
wire ctrl_bankmachine11_req_we;
wire [21:0] ctrl_bankmachine11_req_addr;
wire ctrl_bankmachine11_req_lock;
reg ctrl_bankmachine11_req_wdata_ready;
reg ctrl_bankmachine11_req_rdata_valid;
wire ctrl_bankmachine11_refresh_req;
reg ctrl_bankmachine11_refresh_gnt;
reg ctrl_bankmachine11_cmd_valid;
reg ctrl_bankmachine11_cmd_ready;
reg [14:0] ctrl_bankmachine11_cmd_payload_a;
wire [3:0] ctrl_bankmachine11_cmd_payload_ba;
reg ctrl_bankmachine11_cmd_payload_cas;
reg ctrl_bankmachine11_cmd_payload_ras;
reg ctrl_bankmachine11_cmd_payload_we;
reg ctrl_bankmachine11_cmd_payload_is_cmd;
reg ctrl_bankmachine11_cmd_payload_is_read;
reg ctrl_bankmachine11_cmd_payload_is_write;
reg ctrl_bankmachine11_auto_precharge;
wire ctrl_bankmachine11_sink_valid;
wire ctrl_bankmachine11_sink_ready;
reg ctrl_bankmachine11_sink_first = 1'd0;
reg ctrl_bankmachine11_sink_last = 1'd0;
wire ctrl_bankmachine11_sink_payload_we;
wire [21:0] ctrl_bankmachine11_sink_payload_addr;
wire ctrl_bankmachine11_source_valid;
wire ctrl_bankmachine11_source_ready;
wire ctrl_bankmachine11_source_first;
wire ctrl_bankmachine11_source_last;
wire ctrl_bankmachine11_source_payload_we;
wire [21:0] ctrl_bankmachine11_source_payload_addr;
wire ctrl_bankmachine11_syncfifo11_we;
wire ctrl_bankmachine11_syncfifo11_writable;
wire ctrl_bankmachine11_syncfifo11_re;
wire ctrl_bankmachine11_syncfifo11_readable;
wire [24:0] ctrl_bankmachine11_syncfifo11_din;
wire [24:0] ctrl_bankmachine11_syncfifo11_dout;
reg [3:0] ctrl_bankmachine11_level = 4'd0;
reg ctrl_bankmachine11_replace = 1'd0;
reg [2:0] ctrl_bankmachine11_produce = 3'd0;
reg [2:0] ctrl_bankmachine11_consume = 3'd0;
reg [2:0] ctrl_bankmachine11_wrport_adr;
wire ctrl_bankmachine11_wrport_we;
wire [24:0] ctrl_bankmachine11_wrport_dat_w;
wire ctrl_bankmachine11_do_read;
wire [2:0] ctrl_bankmachine11_rdport_adr;
wire [24:0] ctrl_bankmachine11_rdport_dat_r;
wire ctrl_bankmachine11_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine11_fifo_in_payload_addr;
wire ctrl_bankmachine11_fifo_in_first;
wire ctrl_bankmachine11_fifo_in_last;
wire ctrl_bankmachine11_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine11_fifo_out_payload_addr;
wire ctrl_bankmachine11_fifo_out_first;
wire ctrl_bankmachine11_fifo_out_last;
wire ctrl_bankmachine11_sink_sink_valid;
wire ctrl_bankmachine11_sink_sink_ready;
wire ctrl_bankmachine11_sink_sink_first;
wire ctrl_bankmachine11_sink_sink_last;
wire ctrl_bankmachine11_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine11_sink_sink_payload_addr;
wire ctrl_bankmachine11_source_source_valid;
wire ctrl_bankmachine11_source_source_ready;
wire ctrl_bankmachine11_source_source_first;
wire ctrl_bankmachine11_source_source_last;
wire ctrl_bankmachine11_source_source_payload_we;
wire [21:0] ctrl_bankmachine11_source_source_payload_addr;
wire ctrl_bankmachine11_pipe_valid_sink_valid;
wire ctrl_bankmachine11_pipe_valid_sink_ready;
wire ctrl_bankmachine11_pipe_valid_sink_first;
wire ctrl_bankmachine11_pipe_valid_sink_last;
wire ctrl_bankmachine11_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine11_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine11_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine11_pipe_valid_source_ready;
reg ctrl_bankmachine11_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine11_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine11_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine11_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine11_row = 15'd0;
reg ctrl_bankmachine11_row_opened = 1'd0;
wire ctrl_bankmachine11_row_hit;
reg ctrl_bankmachine11_row_open;
reg ctrl_bankmachine11_row_close;
reg ctrl_bankmachine11_row_col_n_addr_sel;
wire ctrl_bankmachine11_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine11_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine11_twtpcon_count = 4'd0;
wire ctrl_bankmachine11_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine11_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine11_trccon_count = 4'd0;
wire ctrl_bankmachine11_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine11_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine11_trascon_count = 3'd0;
wire ctrl_bankmachine11_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine11_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine11_trtpcon_count = 2'd0;
wire ctrl_bankmachine12_req_valid;
wire ctrl_bankmachine12_req_ready;
wire ctrl_bankmachine12_req_we;
wire [21:0] ctrl_bankmachine12_req_addr;
wire ctrl_bankmachine12_req_lock;
reg ctrl_bankmachine12_req_wdata_ready;
reg ctrl_bankmachine12_req_rdata_valid;
wire ctrl_bankmachine12_refresh_req;
reg ctrl_bankmachine12_refresh_gnt;
reg ctrl_bankmachine12_cmd_valid;
reg ctrl_bankmachine12_cmd_ready;
reg [14:0] ctrl_bankmachine12_cmd_payload_a;
wire [3:0] ctrl_bankmachine12_cmd_payload_ba;
reg ctrl_bankmachine12_cmd_payload_cas;
reg ctrl_bankmachine12_cmd_payload_ras;
reg ctrl_bankmachine12_cmd_payload_we;
reg ctrl_bankmachine12_cmd_payload_is_cmd;
reg ctrl_bankmachine12_cmd_payload_is_read;
reg ctrl_bankmachine12_cmd_payload_is_write;
reg ctrl_bankmachine12_auto_precharge;
wire ctrl_bankmachine12_sink_valid;
wire ctrl_bankmachine12_sink_ready;
reg ctrl_bankmachine12_sink_first = 1'd0;
reg ctrl_bankmachine12_sink_last = 1'd0;
wire ctrl_bankmachine12_sink_payload_we;
wire [21:0] ctrl_bankmachine12_sink_payload_addr;
wire ctrl_bankmachine12_source_valid;
wire ctrl_bankmachine12_source_ready;
wire ctrl_bankmachine12_source_first;
wire ctrl_bankmachine12_source_last;
wire ctrl_bankmachine12_source_payload_we;
wire [21:0] ctrl_bankmachine12_source_payload_addr;
wire ctrl_bankmachine12_syncfifo12_we;
wire ctrl_bankmachine12_syncfifo12_writable;
wire ctrl_bankmachine12_syncfifo12_re;
wire ctrl_bankmachine12_syncfifo12_readable;
wire [24:0] ctrl_bankmachine12_syncfifo12_din;
wire [24:0] ctrl_bankmachine12_syncfifo12_dout;
reg [3:0] ctrl_bankmachine12_level = 4'd0;
reg ctrl_bankmachine12_replace = 1'd0;
reg [2:0] ctrl_bankmachine12_produce = 3'd0;
reg [2:0] ctrl_bankmachine12_consume = 3'd0;
reg [2:0] ctrl_bankmachine12_wrport_adr;
wire ctrl_bankmachine12_wrport_we;
wire [24:0] ctrl_bankmachine12_wrport_dat_w;
wire ctrl_bankmachine12_do_read;
wire [2:0] ctrl_bankmachine12_rdport_adr;
wire [24:0] ctrl_bankmachine12_rdport_dat_r;
wire ctrl_bankmachine12_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine12_fifo_in_payload_addr;
wire ctrl_bankmachine12_fifo_in_first;
wire ctrl_bankmachine12_fifo_in_last;
wire ctrl_bankmachine12_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine12_fifo_out_payload_addr;
wire ctrl_bankmachine12_fifo_out_first;
wire ctrl_bankmachine12_fifo_out_last;
wire ctrl_bankmachine12_sink_sink_valid;
wire ctrl_bankmachine12_sink_sink_ready;
wire ctrl_bankmachine12_sink_sink_first;
wire ctrl_bankmachine12_sink_sink_last;
wire ctrl_bankmachine12_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine12_sink_sink_payload_addr;
wire ctrl_bankmachine12_source_source_valid;
wire ctrl_bankmachine12_source_source_ready;
wire ctrl_bankmachine12_source_source_first;
wire ctrl_bankmachine12_source_source_last;
wire ctrl_bankmachine12_source_source_payload_we;
wire [21:0] ctrl_bankmachine12_source_source_payload_addr;
wire ctrl_bankmachine12_pipe_valid_sink_valid;
wire ctrl_bankmachine12_pipe_valid_sink_ready;
wire ctrl_bankmachine12_pipe_valid_sink_first;
wire ctrl_bankmachine12_pipe_valid_sink_last;
wire ctrl_bankmachine12_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine12_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine12_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine12_pipe_valid_source_ready;
reg ctrl_bankmachine12_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine12_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine12_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine12_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine12_row = 15'd0;
reg ctrl_bankmachine12_row_opened = 1'd0;
wire ctrl_bankmachine12_row_hit;
reg ctrl_bankmachine12_row_open;
reg ctrl_bankmachine12_row_close;
reg ctrl_bankmachine12_row_col_n_addr_sel;
wire ctrl_bankmachine12_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine12_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine12_twtpcon_count = 4'd0;
wire ctrl_bankmachine12_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine12_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine12_trccon_count = 4'd0;
wire ctrl_bankmachine12_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine12_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine12_trascon_count = 3'd0;
wire ctrl_bankmachine12_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine12_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine12_trtpcon_count = 2'd0;
wire ctrl_bankmachine13_req_valid;
wire ctrl_bankmachine13_req_ready;
wire ctrl_bankmachine13_req_we;
wire [21:0] ctrl_bankmachine13_req_addr;
wire ctrl_bankmachine13_req_lock;
reg ctrl_bankmachine13_req_wdata_ready;
reg ctrl_bankmachine13_req_rdata_valid;
wire ctrl_bankmachine13_refresh_req;
reg ctrl_bankmachine13_refresh_gnt;
reg ctrl_bankmachine13_cmd_valid;
reg ctrl_bankmachine13_cmd_ready;
reg [14:0] ctrl_bankmachine13_cmd_payload_a;
wire [3:0] ctrl_bankmachine13_cmd_payload_ba;
reg ctrl_bankmachine13_cmd_payload_cas;
reg ctrl_bankmachine13_cmd_payload_ras;
reg ctrl_bankmachine13_cmd_payload_we;
reg ctrl_bankmachine13_cmd_payload_is_cmd;
reg ctrl_bankmachine13_cmd_payload_is_read;
reg ctrl_bankmachine13_cmd_payload_is_write;
reg ctrl_bankmachine13_auto_precharge;
wire ctrl_bankmachine13_sink_valid;
wire ctrl_bankmachine13_sink_ready;
reg ctrl_bankmachine13_sink_first = 1'd0;
reg ctrl_bankmachine13_sink_last = 1'd0;
wire ctrl_bankmachine13_sink_payload_we;
wire [21:0] ctrl_bankmachine13_sink_payload_addr;
wire ctrl_bankmachine13_source_valid;
wire ctrl_bankmachine13_source_ready;
wire ctrl_bankmachine13_source_first;
wire ctrl_bankmachine13_source_last;
wire ctrl_bankmachine13_source_payload_we;
wire [21:0] ctrl_bankmachine13_source_payload_addr;
wire ctrl_bankmachine13_syncfifo13_we;
wire ctrl_bankmachine13_syncfifo13_writable;
wire ctrl_bankmachine13_syncfifo13_re;
wire ctrl_bankmachine13_syncfifo13_readable;
wire [24:0] ctrl_bankmachine13_syncfifo13_din;
wire [24:0] ctrl_bankmachine13_syncfifo13_dout;
reg [3:0] ctrl_bankmachine13_level = 4'd0;
reg ctrl_bankmachine13_replace = 1'd0;
reg [2:0] ctrl_bankmachine13_produce = 3'd0;
reg [2:0] ctrl_bankmachine13_consume = 3'd0;
reg [2:0] ctrl_bankmachine13_wrport_adr;
wire ctrl_bankmachine13_wrport_we;
wire [24:0] ctrl_bankmachine13_wrport_dat_w;
wire ctrl_bankmachine13_do_read;
wire [2:0] ctrl_bankmachine13_rdport_adr;
wire [24:0] ctrl_bankmachine13_rdport_dat_r;
wire ctrl_bankmachine13_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine13_fifo_in_payload_addr;
wire ctrl_bankmachine13_fifo_in_first;
wire ctrl_bankmachine13_fifo_in_last;
wire ctrl_bankmachine13_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine13_fifo_out_payload_addr;
wire ctrl_bankmachine13_fifo_out_first;
wire ctrl_bankmachine13_fifo_out_last;
wire ctrl_bankmachine13_sink_sink_valid;
wire ctrl_bankmachine13_sink_sink_ready;
wire ctrl_bankmachine13_sink_sink_first;
wire ctrl_bankmachine13_sink_sink_last;
wire ctrl_bankmachine13_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine13_sink_sink_payload_addr;
wire ctrl_bankmachine13_source_source_valid;
wire ctrl_bankmachine13_source_source_ready;
wire ctrl_bankmachine13_source_source_first;
wire ctrl_bankmachine13_source_source_last;
wire ctrl_bankmachine13_source_source_payload_we;
wire [21:0] ctrl_bankmachine13_source_source_payload_addr;
wire ctrl_bankmachine13_pipe_valid_sink_valid;
wire ctrl_bankmachine13_pipe_valid_sink_ready;
wire ctrl_bankmachine13_pipe_valid_sink_first;
wire ctrl_bankmachine13_pipe_valid_sink_last;
wire ctrl_bankmachine13_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine13_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine13_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine13_pipe_valid_source_ready;
reg ctrl_bankmachine13_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine13_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine13_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine13_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine13_row = 15'd0;
reg ctrl_bankmachine13_row_opened = 1'd0;
wire ctrl_bankmachine13_row_hit;
reg ctrl_bankmachine13_row_open;
reg ctrl_bankmachine13_row_close;
reg ctrl_bankmachine13_row_col_n_addr_sel;
wire ctrl_bankmachine13_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine13_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine13_twtpcon_count = 4'd0;
wire ctrl_bankmachine13_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine13_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine13_trccon_count = 4'd0;
wire ctrl_bankmachine13_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine13_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine13_trascon_count = 3'd0;
wire ctrl_bankmachine13_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine13_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine13_trtpcon_count = 2'd0;
wire ctrl_bankmachine14_req_valid;
wire ctrl_bankmachine14_req_ready;
wire ctrl_bankmachine14_req_we;
wire [21:0] ctrl_bankmachine14_req_addr;
wire ctrl_bankmachine14_req_lock;
reg ctrl_bankmachine14_req_wdata_ready;
reg ctrl_bankmachine14_req_rdata_valid;
wire ctrl_bankmachine14_refresh_req;
reg ctrl_bankmachine14_refresh_gnt;
reg ctrl_bankmachine14_cmd_valid;
reg ctrl_bankmachine14_cmd_ready;
reg [14:0] ctrl_bankmachine14_cmd_payload_a;
wire [3:0] ctrl_bankmachine14_cmd_payload_ba;
reg ctrl_bankmachine14_cmd_payload_cas;
reg ctrl_bankmachine14_cmd_payload_ras;
reg ctrl_bankmachine14_cmd_payload_we;
reg ctrl_bankmachine14_cmd_payload_is_cmd;
reg ctrl_bankmachine14_cmd_payload_is_read;
reg ctrl_bankmachine14_cmd_payload_is_write;
reg ctrl_bankmachine14_auto_precharge;
wire ctrl_bankmachine14_sink_valid;
wire ctrl_bankmachine14_sink_ready;
reg ctrl_bankmachine14_sink_first = 1'd0;
reg ctrl_bankmachine14_sink_last = 1'd0;
wire ctrl_bankmachine14_sink_payload_we;
wire [21:0] ctrl_bankmachine14_sink_payload_addr;
wire ctrl_bankmachine14_source_valid;
wire ctrl_bankmachine14_source_ready;
wire ctrl_bankmachine14_source_first;
wire ctrl_bankmachine14_source_last;
wire ctrl_bankmachine14_source_payload_we;
wire [21:0] ctrl_bankmachine14_source_payload_addr;
wire ctrl_bankmachine14_syncfifo14_we;
wire ctrl_bankmachine14_syncfifo14_writable;
wire ctrl_bankmachine14_syncfifo14_re;
wire ctrl_bankmachine14_syncfifo14_readable;
wire [24:0] ctrl_bankmachine14_syncfifo14_din;
wire [24:0] ctrl_bankmachine14_syncfifo14_dout;
reg [3:0] ctrl_bankmachine14_level = 4'd0;
reg ctrl_bankmachine14_replace = 1'd0;
reg [2:0] ctrl_bankmachine14_produce = 3'd0;
reg [2:0] ctrl_bankmachine14_consume = 3'd0;
reg [2:0] ctrl_bankmachine14_wrport_adr;
wire ctrl_bankmachine14_wrport_we;
wire [24:0] ctrl_bankmachine14_wrport_dat_w;
wire ctrl_bankmachine14_do_read;
wire [2:0] ctrl_bankmachine14_rdport_adr;
wire [24:0] ctrl_bankmachine14_rdport_dat_r;
wire ctrl_bankmachine14_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine14_fifo_in_payload_addr;
wire ctrl_bankmachine14_fifo_in_first;
wire ctrl_bankmachine14_fifo_in_last;
wire ctrl_bankmachine14_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine14_fifo_out_payload_addr;
wire ctrl_bankmachine14_fifo_out_first;
wire ctrl_bankmachine14_fifo_out_last;
wire ctrl_bankmachine14_sink_sink_valid;
wire ctrl_bankmachine14_sink_sink_ready;
wire ctrl_bankmachine14_sink_sink_first;
wire ctrl_bankmachine14_sink_sink_last;
wire ctrl_bankmachine14_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine14_sink_sink_payload_addr;
wire ctrl_bankmachine14_source_source_valid;
wire ctrl_bankmachine14_source_source_ready;
wire ctrl_bankmachine14_source_source_first;
wire ctrl_bankmachine14_source_source_last;
wire ctrl_bankmachine14_source_source_payload_we;
wire [21:0] ctrl_bankmachine14_source_source_payload_addr;
wire ctrl_bankmachine14_pipe_valid_sink_valid;
wire ctrl_bankmachine14_pipe_valid_sink_ready;
wire ctrl_bankmachine14_pipe_valid_sink_first;
wire ctrl_bankmachine14_pipe_valid_sink_last;
wire ctrl_bankmachine14_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine14_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine14_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine14_pipe_valid_source_ready;
reg ctrl_bankmachine14_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine14_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine14_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine14_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine14_row = 15'd0;
reg ctrl_bankmachine14_row_opened = 1'd0;
wire ctrl_bankmachine14_row_hit;
reg ctrl_bankmachine14_row_open;
reg ctrl_bankmachine14_row_close;
reg ctrl_bankmachine14_row_col_n_addr_sel;
wire ctrl_bankmachine14_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine14_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine14_twtpcon_count = 4'd0;
wire ctrl_bankmachine14_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine14_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine14_trccon_count = 4'd0;
wire ctrl_bankmachine14_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine14_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine14_trascon_count = 3'd0;
wire ctrl_bankmachine14_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine14_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine14_trtpcon_count = 2'd0;
wire ctrl_bankmachine15_req_valid;
wire ctrl_bankmachine15_req_ready;
wire ctrl_bankmachine15_req_we;
wire [21:0] ctrl_bankmachine15_req_addr;
wire ctrl_bankmachine15_req_lock;
reg ctrl_bankmachine15_req_wdata_ready;
reg ctrl_bankmachine15_req_rdata_valid;
wire ctrl_bankmachine15_refresh_req;
reg ctrl_bankmachine15_refresh_gnt;
reg ctrl_bankmachine15_cmd_valid;
reg ctrl_bankmachine15_cmd_ready;
reg [14:0] ctrl_bankmachine15_cmd_payload_a;
wire [3:0] ctrl_bankmachine15_cmd_payload_ba;
reg ctrl_bankmachine15_cmd_payload_cas;
reg ctrl_bankmachine15_cmd_payload_ras;
reg ctrl_bankmachine15_cmd_payload_we;
reg ctrl_bankmachine15_cmd_payload_is_cmd;
reg ctrl_bankmachine15_cmd_payload_is_read;
reg ctrl_bankmachine15_cmd_payload_is_write;
reg ctrl_bankmachine15_auto_precharge;
wire ctrl_bankmachine15_sink_valid;
wire ctrl_bankmachine15_sink_ready;
reg ctrl_bankmachine15_sink_first = 1'd0;
reg ctrl_bankmachine15_sink_last = 1'd0;
wire ctrl_bankmachine15_sink_payload_we;
wire [21:0] ctrl_bankmachine15_sink_payload_addr;
wire ctrl_bankmachine15_source_valid;
wire ctrl_bankmachine15_source_ready;
wire ctrl_bankmachine15_source_first;
wire ctrl_bankmachine15_source_last;
wire ctrl_bankmachine15_source_payload_we;
wire [21:0] ctrl_bankmachine15_source_payload_addr;
wire ctrl_bankmachine15_syncfifo15_we;
wire ctrl_bankmachine15_syncfifo15_writable;
wire ctrl_bankmachine15_syncfifo15_re;
wire ctrl_bankmachine15_syncfifo15_readable;
wire [24:0] ctrl_bankmachine15_syncfifo15_din;
wire [24:0] ctrl_bankmachine15_syncfifo15_dout;
reg [3:0] ctrl_bankmachine15_level = 4'd0;
reg ctrl_bankmachine15_replace = 1'd0;
reg [2:0] ctrl_bankmachine15_produce = 3'd0;
reg [2:0] ctrl_bankmachine15_consume = 3'd0;
reg [2:0] ctrl_bankmachine15_wrport_adr;
wire ctrl_bankmachine15_wrport_we;
wire [24:0] ctrl_bankmachine15_wrport_dat_w;
wire ctrl_bankmachine15_do_read;
wire [2:0] ctrl_bankmachine15_rdport_adr;
wire [24:0] ctrl_bankmachine15_rdport_dat_r;
wire ctrl_bankmachine15_fifo_in_payload_we;
wire [21:0] ctrl_bankmachine15_fifo_in_payload_addr;
wire ctrl_bankmachine15_fifo_in_first;
wire ctrl_bankmachine15_fifo_in_last;
wire ctrl_bankmachine15_fifo_out_payload_we;
wire [21:0] ctrl_bankmachine15_fifo_out_payload_addr;
wire ctrl_bankmachine15_fifo_out_first;
wire ctrl_bankmachine15_fifo_out_last;
wire ctrl_bankmachine15_sink_sink_valid;
wire ctrl_bankmachine15_sink_sink_ready;
wire ctrl_bankmachine15_sink_sink_first;
wire ctrl_bankmachine15_sink_sink_last;
wire ctrl_bankmachine15_sink_sink_payload_we;
wire [21:0] ctrl_bankmachine15_sink_sink_payload_addr;
wire ctrl_bankmachine15_source_source_valid;
wire ctrl_bankmachine15_source_source_ready;
wire ctrl_bankmachine15_source_source_first;
wire ctrl_bankmachine15_source_source_last;
wire ctrl_bankmachine15_source_source_payload_we;
wire [21:0] ctrl_bankmachine15_source_source_payload_addr;
wire ctrl_bankmachine15_pipe_valid_sink_valid;
wire ctrl_bankmachine15_pipe_valid_sink_ready;
wire ctrl_bankmachine15_pipe_valid_sink_first;
wire ctrl_bankmachine15_pipe_valid_sink_last;
wire ctrl_bankmachine15_pipe_valid_sink_payload_we;
wire [21:0] ctrl_bankmachine15_pipe_valid_sink_payload_addr;
reg ctrl_bankmachine15_pipe_valid_source_valid = 1'd0;
wire ctrl_bankmachine15_pipe_valid_source_ready;
reg ctrl_bankmachine15_pipe_valid_source_first = 1'd0;
reg ctrl_bankmachine15_pipe_valid_source_last = 1'd0;
reg ctrl_bankmachine15_pipe_valid_source_payload_we = 1'd0;
reg [21:0] ctrl_bankmachine15_pipe_valid_source_payload_addr = 22'd0;
reg [14:0] ctrl_bankmachine15_row = 15'd0;
reg ctrl_bankmachine15_row_opened = 1'd0;
wire ctrl_bankmachine15_row_hit;
reg ctrl_bankmachine15_row_open;
reg ctrl_bankmachine15_row_close;
reg ctrl_bankmachine15_row_col_n_addr_sel;
wire ctrl_bankmachine15_twtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine15_twtpcon_ready = 1'd0;
reg [3:0] ctrl_bankmachine15_twtpcon_count = 4'd0;
wire ctrl_bankmachine15_trccon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine15_trccon_ready = 1'd0;
reg [3:0] ctrl_bankmachine15_trccon_count = 4'd0;
wire ctrl_bankmachine15_trascon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine15_trascon_ready = 1'd0;
reg [2:0] ctrl_bankmachine15_trascon_count = 3'd0;
wire ctrl_bankmachine15_trtpcon_valid;
(* no_retiming = "true" *) reg ctrl_bankmachine15_trtpcon_ready = 1'd0;
reg [1:0] ctrl_bankmachine15_trtpcon_count = 2'd0;
wire ctrl_ras_allowed;
wire ctrl_cas_allowed;
reg ctrl_choose_cmd_want_reads = 1'd0;
reg ctrl_choose_cmd_want_writes = 1'd0;
reg ctrl_choose_cmd_want_cmds;
reg ctrl_choose_cmd_want_activates;
wire ctrl_choose_cmd_cmd_valid;
reg ctrl_choose_cmd_cmd_ready;
wire [14:0] ctrl_choose_cmd_cmd_payload_a;
wire [3:0] ctrl_choose_cmd_cmd_payload_ba;
reg ctrl_choose_cmd_cmd_payload_cas;
reg ctrl_choose_cmd_cmd_payload_ras;
reg ctrl_choose_cmd_cmd_payload_we;
wire ctrl_choose_cmd_cmd_payload_is_cmd;
wire ctrl_choose_cmd_cmd_payload_is_read;
wire ctrl_choose_cmd_cmd_payload_is_write;
reg [15:0] ctrl_choose_cmd_requests;
wire [15:0] ctrl_choose_cmd_request;
reg [3:0] ctrl_choose_cmd_grant = 4'd0;
wire ctrl_choose_cmd_ce;
reg ctrl_choose_req_want_reads;
reg ctrl_choose_req_want_writes;
reg ctrl_choose_req_want_cmds = 1'd0;
reg ctrl_choose_req_want_activates = 1'd0;
wire ctrl_choose_req_cmd_valid;
reg ctrl_choose_req_cmd_ready;
wire [14:0] ctrl_choose_req_cmd_payload_a;
wire [3:0] ctrl_choose_req_cmd_payload_ba;
reg ctrl_choose_req_cmd_payload_cas;
reg ctrl_choose_req_cmd_payload_ras;
reg ctrl_choose_req_cmd_payload_we;
wire ctrl_choose_req_cmd_payload_is_cmd;
wire ctrl_choose_req_cmd_payload_is_read;
wire ctrl_choose_req_cmd_payload_is_write;
reg [15:0] ctrl_choose_req_requests;
wire [15:0] ctrl_choose_req_request;
reg [3:0] ctrl_choose_req_grant = 4'd0;
wire ctrl_choose_req_ce;
reg ctrl_stream_slot = 1'd0;
reg [14:0] ctrl_nop_a = 15'd0;
reg [3:0] ctrl_nop_ba = 4'd0;
reg [1:0] ctrl_steerer_sel0;
reg [1:0] ctrl_steerer_sel1;
reg [1:0] ctrl_steerer_sel2;
reg [1:0] ctrl_steerer_sel3;
reg ctrl_steerer0 = 1'd1;
reg ctrl_steerer1 = 1'd1;
reg [3:0] ctrl_steerer_bank0 = 4'd0;
reg [14:0] ctrl_steerer_address0 = 15'd0;
reg ctrl_steerer2 = 1'd1;
reg ctrl_steerer3 = 1'd1;
reg [3:0] ctrl_steerer_bank1 = 4'd0;
reg [14:0] ctrl_steerer_address1 = 15'd0;
reg ctrl_steerer4 = 1'd1;
reg ctrl_steerer5 = 1'd1;
reg [3:0] ctrl_steerer_bank2 = 4'd0;
reg [14:0] ctrl_steerer_address2 = 15'd0;
reg ctrl_steerer6 = 1'd1;
reg ctrl_steerer7 = 1'd1;
reg [3:0] ctrl_steerer_bank3 = 4'd0;
reg [14:0] ctrl_steerer_address3 = 15'd0;
wire ctrl_trrdcon_valid;
(* no_retiming = "true" *) reg ctrl_trrdcon_ready = 1'd0;
reg ctrl_trrdcon_count = 1'd0;
wire ctrl_tfawcon_valid;
(* no_retiming = "true" *) reg ctrl_tfawcon_ready = 1'd1;
reg [3:0] ctrl_tfawcon_self = 4'd0;
wire [2:0] ctrl_tfawcon_count;
wire ctrl_tccdcon_valid;
(* no_retiming = "true" *) reg ctrl_tccdcon_ready = 1'd0;
reg ctrl_tccdcon_count = 1'd0;
wire ctrl_twtrcon_valid;
(* no_retiming = "true" *) reg ctrl_twtrcon_ready = 1'd0;
reg [2:0] ctrl_twtrcon_count = 3'd0;
wire ctrl_read_available;
wire ctrl_write_available;
reg ctrl_en0;
wire ctrl_max_time0;
reg [5:0] ctrl_time0 = 6'd0;
reg ctrl_en1;
wire ctrl_max_time1;
reg [4:0] ctrl_time1 = 5'd0;
wire ctrl_go_to_refresh;
wire p_cmd_valid;
wire p_cmd_ready;
wire p_cmd_last;
wire p_cmd_payload_we;
wire [25:0] p_cmd_payload_addr;
wire p_wdata_valid;
wire p_wdata_ready;
wire [511:0] p_wdata_payload_data;
wire [63:0] p_wdata_payload_we;
wire p_rdata_valid;
wire p_rdata_ready;
wire [511:0] p_rdata_payload_data;
reg n_cmd_valid;
wire n_cmd_ready;
reg n_cmd_last;
reg n_cmd_payload_we;
reg [26:0] n_cmd_payload_addr;
wire n_wdata_valid;
wire n_wdata_ready;
wire [255:0] n_wdata_payload_data;
wire [31:0] n_wdata_payload_we;
wire n_rdata_valid;
wire n_rdata_ready;
reg n_rdata_first = 1'd0;
reg n_rdata_last = 1'd0;
wire [255:0] n_rdata_payload_data;
reg aw_first = 1'd0;
reg aw_last = 1'd0;
reg aw_payload_lock = 1'd0;
reg [2:0] aw_payload_prot = 3'd0;
reg [3:0] aw_payload_cache = 4'd0;
reg [3:0] aw_payload_qos = 4'd0;
reg [3:0] aw_payload_region = 4'd0;
reg aw_param_dest = 1'd0;
reg aw_param_user = 1'd0;
reg w_first = 1'd0;
reg w_param_id = 1'd0;
reg w_param_dest = 1'd0;
reg w_param_user = 1'd0;
wire b_first;
wire b_last;
reg ar_first = 1'd0;
reg ar_last = 1'd0;
reg ar_payload_lock = 1'd0;
reg [2:0] ar_payload_prot = 3'd0;
reg [3:0] ar_payload_cache = 4'd0;
reg [3:0] ar_payload_qos = 4'd0;
reg [3:0] ar_payload_region = 4'd0;
reg ar_param_dest = 1'd0;
reg ar_param_user = 1'd0;
wire r_first;
wire r_param_dest;
wire r_param_user;
wire write_cmd_request;
wire write_cmd_grant;
wire write_can_write;
wire write_aw_valid;
reg write_aw_ready;
wire write_aw_first;
wire write_aw_last;
wire [63:0] write_aw_payload_addr;
wire [19:0] write_aw_param_id;
wire write_sink_sink_valid;
wire write_sink_sink_ready;
wire write_sink_sink_first;
wire write_sink_sink_last;
wire [63:0] write_sink_sink_payload_addr;
wire [1:0] write_sink_sink_payload_burst;
wire [7:0] write_sink_sink_payload_len;
wire [2:0] write_sink_sink_payload_size;
wire write_sink_sink_payload_lock;
wire [2:0] write_sink_sink_payload_prot;
wire [3:0] write_sink_sink_payload_cache;
wire [3:0] write_sink_sink_payload_qos;
wire [3:0] write_sink_sink_payload_region;
wire [19:0] write_sink_sink_param_id;
wire write_sink_sink_param_dest;
wire write_sink_sink_param_user;
wire write_source_source_valid;
reg write_source_source_ready;
wire write_source_source_first;
wire write_source_source_last;
wire [63:0] write_source_source_payload_addr;
wire [1:0] write_source_source_payload_burst;
wire [7:0] write_source_source_payload_len;
wire [2:0] write_source_source_payload_size;
wire write_source_source_payload_lock;
wire [2:0] write_source_source_payload_prot;
wire [3:0] write_source_source_payload_cache;
wire [3:0] write_source_source_payload_qos;
wire [3:0] write_source_source_payload_region;
wire [19:0] write_source_source_param_id;
wire write_source_source_param_dest;
wire write_source_source_param_user;
wire write_pipe_valid_sink_valid;
wire write_pipe_valid_sink_ready;
wire write_pipe_valid_sink_first;
wire write_pipe_valid_sink_last;
wire [63:0] write_pipe_valid_sink_payload_addr;
wire [1:0] write_pipe_valid_sink_payload_burst;
wire [7:0] write_pipe_valid_sink_payload_len;
wire [2:0] write_pipe_valid_sink_payload_size;
wire write_pipe_valid_sink_payload_lock;
wire [2:0] write_pipe_valid_sink_payload_prot;
wire [3:0] write_pipe_valid_sink_payload_cache;
wire [3:0] write_pipe_valid_sink_payload_qos;
wire [3:0] write_pipe_valid_sink_payload_region;
wire [19:0] write_pipe_valid_sink_param_id;
wire write_pipe_valid_sink_param_dest;
wire write_pipe_valid_sink_param_user;
reg write_pipe_valid_source_valid = 1'd0;
wire write_pipe_valid_source_ready;
reg write_pipe_valid_source_first = 1'd0;
reg write_pipe_valid_source_last = 1'd0;
reg [63:0] write_pipe_valid_source_payload_addr = 64'd0;
reg [1:0] write_pipe_valid_source_payload_burst = 2'd0;
reg [7:0] write_pipe_valid_source_payload_len = 8'd0;
reg [2:0] write_pipe_valid_source_payload_size = 3'd0;
reg write_pipe_valid_source_payload_lock = 1'd0;
reg [2:0] write_pipe_valid_source_payload_prot = 3'd0;
reg [3:0] write_pipe_valid_source_payload_cache = 4'd0;
reg [3:0] write_pipe_valid_source_payload_qos = 4'd0;
reg [3:0] write_pipe_valid_source_payload_region = 4'd0;
reg [19:0] write_pipe_valid_source_param_id = 20'd0;
reg write_pipe_valid_source_param_dest = 1'd0;
reg write_pipe_valid_source_param_user = 1'd0;
reg [7:0] write_beat_count = 8'd0;
wire [11:0] write_beat_size;
reg signed [12:0] write_beat_offset = 13'sd0;
wire [11:0] write_beat_wrap;
reg write_w_buffer_sink_valid;
wire write_w_buffer_sink_ready;
wire write_w_buffer_sink_first;
wire write_w_buffer_sink_last;
wire [255:0] write_w_buffer_sink_payload_data;
wire [31:0] write_w_buffer_sink_payload_strb;
wire [19:0] write_w_buffer_sink_param_id;
wire write_w_buffer_sink_param_dest;
wire write_w_buffer_sink_param_user;
wire write_w_buffer_source_valid;
wire write_w_buffer_source_ready;
wire write_w_buffer_source_first;
wire write_w_buffer_source_last;
wire [255:0] write_w_buffer_source_payload_data;
wire [31:0] write_w_buffer_source_payload_strb;
wire [19:0] write_w_buffer_source_param_id;
wire write_w_buffer_source_param_dest;
wire write_w_buffer_source_param_user;
wire write_w_buffer_re;
reg write_w_buffer_readable = 1'd0;
wire write_w_buffer_syncfifo_we;
wire write_w_buffer_syncfifo_writable;
wire write_w_buffer_syncfifo_re;
wire write_w_buffer_syncfifo_readable;
wire [311:0] write_w_buffer_syncfifo_din;
wire [311:0] write_w_buffer_syncfifo_dout;
reg [4:0] write_w_buffer_level0 = 5'd0;
reg write_w_buffer_replace = 1'd0;
reg [3:0] write_w_buffer_produce = 4'd0;
reg [3:0] write_w_buffer_consume = 4'd0;
reg [3:0] write_w_buffer_wrport_adr;
wire write_w_buffer_wrport_we;
wire [311:0] write_w_buffer_wrport_dat_w;
wire write_w_buffer_do_read;
wire [3:0] write_w_buffer_rdport_adr;
wire [311:0] write_w_buffer_rdport_dat_r;
wire write_w_buffer_rdport_re;
wire [4:0] write_w_buffer_level1;
wire [255:0] write_w_buffer_fifo_in_payload_data;
wire [31:0] write_w_buffer_fifo_in_payload_strb;
wire [19:0] write_w_buffer_fifo_in_param_id;
wire write_w_buffer_fifo_in_param_dest;
wire write_w_buffer_fifo_in_param_user;
wire write_w_buffer_fifo_in_first;
wire write_w_buffer_fifo_in_last;
wire [255:0] write_w_buffer_fifo_out_payload_data;
wire [31:0] write_w_buffer_fifo_out_payload_strb;
wire [19:0] write_w_buffer_fifo_out_param_id;
wire write_w_buffer_fifo_out_param_dest;
wire write_w_buffer_fifo_out_param_user;
wire write_w_buffer_fifo_out_first;
wire write_w_buffer_fifo_out_last;
wire write_id_buffer_sink_valid;
wire write_id_buffer_sink_ready;
reg write_id_buffer_sink_first = 1'd0;
reg write_id_buffer_sink_last = 1'd0;
wire [19:0] write_id_buffer_sink_payload_id;
wire write_id_buffer_source_valid;
reg write_id_buffer_source_ready;
wire write_id_buffer_source_first;
wire write_id_buffer_source_last;
wire [19:0] write_id_buffer_source_payload_id;
wire write_id_buffer_syncfifo_we;
wire write_id_buffer_syncfifo_writable;
wire write_id_buffer_syncfifo_re;
wire write_id_buffer_syncfifo_readable;
wire [21:0] write_id_buffer_syncfifo_din;
wire [21:0] write_id_buffer_syncfifo_dout;
reg [4:0] write_id_buffer_level = 5'd0;
reg write_id_buffer_replace = 1'd0;
reg [3:0] write_id_buffer_produce = 4'd0;
reg [3:0] write_id_buffer_consume = 4'd0;
reg [3:0] write_id_buffer_wrport_adr;
wire write_id_buffer_wrport_we;
wire [21:0] write_id_buffer_wrport_dat_w;
wire write_id_buffer_do_read;
wire [3:0] write_id_buffer_rdport_adr;
wire [21:0] write_id_buffer_rdport_dat_r;
wire [19:0] write_id_buffer_fifo_in_payload_id;
wire write_id_buffer_fifo_in_first;
wire write_id_buffer_fifo_in_last;
wire [19:0] write_id_buffer_fifo_out_payload_id;
wire write_id_buffer_fifo_out_first;
wire write_id_buffer_fifo_out_last;
reg write_resp_buffer_sink_valid;
wire write_resp_buffer_sink_ready;
reg write_resp_buffer_sink_first = 1'd0;
reg write_resp_buffer_sink_last = 1'd0;
reg [19:0] write_resp_buffer_sink_payload_id;
reg [1:0] write_resp_buffer_sink_payload_resp;
wire write_resp_buffer_source_valid;
wire write_resp_buffer_source_ready;
wire write_resp_buffer_source_first;
wire write_resp_buffer_source_last;
wire [19:0] write_resp_buffer_source_payload_id;
wire [1:0] write_resp_buffer_source_payload_resp;
wire write_resp_buffer_syncfifo_we;
wire write_resp_buffer_syncfifo_writable;
wire write_resp_buffer_syncfifo_re;
wire write_resp_buffer_syncfifo_readable;
wire [23:0] write_resp_buffer_syncfifo_din;
wire [23:0] write_resp_buffer_syncfifo_dout;
reg [4:0] write_resp_buffer_level = 5'd0;
reg write_resp_buffer_replace = 1'd0;
reg [3:0] write_resp_buffer_produce = 4'd0;
reg [3:0] write_resp_buffer_consume = 4'd0;
reg [3:0] write_resp_buffer_wrport_adr;
wire write_resp_buffer_wrport_we;
wire [23:0] write_resp_buffer_wrport_dat_w;
wire write_resp_buffer_do_read;
wire [3:0] write_resp_buffer_rdport_adr;
wire [23:0] write_resp_buffer_rdport_dat_r;
wire [19:0] write_resp_buffer_fifo_in_payload_id;
wire [1:0] write_resp_buffer_fifo_in_payload_resp;
wire write_resp_buffer_fifo_in_first;
wire write_resp_buffer_fifo_in_last;
wire [19:0] write_resp_buffer_fifo_out_payload_id;
wire [1:0] write_resp_buffer_fifo_out_payload_resp;
wire write_resp_buffer_fifo_out_first;
wire write_resp_buffer_fifo_out_last;
wire write_w_buffer_queue;
wire write_w_buffer_dequeue;
reg [4:0] write_w_buffer_level2 = 5'd0;
reg [4:0] write_w_unclaimed = 5'd0;
wire write_w_buffer_accept;
wire write_resp_queue;
wire write_resp_dequeue;
reg [4:0] write_resp_level = 5'd0;
wire write_can_resp;
reg write_axi_w_connect = 1'd1;
wire write_w_buffer_send;
wire read_cmd_request;
wire read_cmd_grant;
wire read_can_read;
wire read_ar_valid;
reg read_ar_ready;
wire read_ar_first;
wire read_ar_last;
wire [63:0] read_ar_payload_addr;
wire [19:0] read_ar_param_id;
wire read_sink_sink_valid;
wire read_sink_sink_ready;
wire read_sink_sink_first;
wire read_sink_sink_last;
wire [63:0] read_sink_sink_payload_addr;
wire [1:0] read_sink_sink_payload_burst;
wire [7:0] read_sink_sink_payload_len;
wire [2:0] read_sink_sink_payload_size;
wire read_sink_sink_payload_lock;
wire [2:0] read_sink_sink_payload_prot;
wire [3:0] read_sink_sink_payload_cache;
wire [3:0] read_sink_sink_payload_qos;
wire [3:0] read_sink_sink_payload_region;
wire [19:0] read_sink_sink_param_id;
wire read_sink_sink_param_dest;
wire read_sink_sink_param_user;
wire read_source_source_valid;
reg read_source_source_ready;
wire read_source_source_first;
wire read_source_source_last;
wire [63:0] read_source_source_payload_addr;
wire [1:0] read_source_source_payload_burst;
wire [7:0] read_source_source_payload_len;
wire [2:0] read_source_source_payload_size;
wire read_source_source_payload_lock;
wire [2:0] read_source_source_payload_prot;
wire [3:0] read_source_source_payload_cache;
wire [3:0] read_source_source_payload_qos;
wire [3:0] read_source_source_payload_region;
wire [19:0] read_source_source_param_id;
wire read_source_source_param_dest;
wire read_source_source_param_user;
wire read_pipe_valid_sink_valid;
wire read_pipe_valid_sink_ready;
wire read_pipe_valid_sink_first;
wire read_pipe_valid_sink_last;
wire [63:0] read_pipe_valid_sink_payload_addr;
wire [1:0] read_pipe_valid_sink_payload_burst;
wire [7:0] read_pipe_valid_sink_payload_len;
wire [2:0] read_pipe_valid_sink_payload_size;
wire read_pipe_valid_sink_payload_lock;
wire [2:0] read_pipe_valid_sink_payload_prot;
wire [3:0] read_pipe_valid_sink_payload_cache;
wire [3:0] read_pipe_valid_sink_payload_qos;
wire [3:0] read_pipe_valid_sink_payload_region;
wire [19:0] read_pipe_valid_sink_param_id;
wire read_pipe_valid_sink_param_dest;
wire read_pipe_valid_sink_param_user;
reg read_pipe_valid_source_valid = 1'd0;
wire read_pipe_valid_source_ready;
reg read_pipe_valid_source_first = 1'd0;
reg read_pipe_valid_source_last = 1'd0;
reg [63:0] read_pipe_valid_source_payload_addr = 64'd0;
reg [1:0] read_pipe_valid_source_payload_burst = 2'd0;
reg [7:0] read_pipe_valid_source_payload_len = 8'd0;
reg [2:0] read_pipe_valid_source_payload_size = 3'd0;
reg read_pipe_valid_source_payload_lock = 1'd0;
reg [2:0] read_pipe_valid_source_payload_prot = 3'd0;
reg [3:0] read_pipe_valid_source_payload_cache = 4'd0;
reg [3:0] read_pipe_valid_source_payload_qos = 4'd0;
reg [3:0] read_pipe_valid_source_payload_region = 4'd0;
reg [19:0] read_pipe_valid_source_param_id = 20'd0;
reg read_pipe_valid_source_param_dest = 1'd0;
reg read_pipe_valid_source_param_user = 1'd0;
reg [7:0] read_beat_count = 8'd0;
wire [11:0] read_beat_size;
reg signed [12:0] read_beat_offset = 13'sd0;
wire [11:0] read_beat_wrap;
wire read_r_buffer_sink_valid;
wire read_r_buffer_sink_ready;
wire read_r_buffer_sink_first;
wire read_r_buffer_sink_last;
reg [1:0] read_r_buffer_sink_payload_resp = 2'd0;
wire [255:0] read_r_buffer_sink_payload_data;
reg [19:0] read_r_buffer_sink_param_id = 20'd0;
reg read_r_buffer_sink_param_dest = 1'd0;
reg read_r_buffer_sink_param_user = 1'd0;
wire read_r_buffer_source_valid;
wire read_r_buffer_source_ready;
wire read_r_buffer_source_first;
wire read_r_buffer_source_last;
wire [1:0] read_r_buffer_source_payload_resp;
wire [255:0] read_r_buffer_source_payload_data;
wire [19:0] read_r_buffer_source_param_id;
wire read_r_buffer_source_param_dest;
wire read_r_buffer_source_param_user;
wire read_r_buffer_re;
reg read_r_buffer_readable = 1'd0;
wire read_r_buffer_syncfifo_we;
wire read_r_buffer_syncfifo_writable;
wire read_r_buffer_syncfifo_re;
wire read_r_buffer_syncfifo_readable;
wire [281:0] read_r_buffer_syncfifo_din;
wire [281:0] read_r_buffer_syncfifo_dout;
reg [4:0] read_r_buffer_level0 = 5'd0;
reg read_r_buffer_replace = 1'd0;
reg [3:0] read_r_buffer_produce = 4'd0;
reg [3:0] read_r_buffer_consume = 4'd0;
reg [3:0] read_r_buffer_wrport_adr;
wire read_r_buffer_wrport_we;
wire [281:0] read_r_buffer_wrport_dat_w;
wire read_r_buffer_do_read;
wire [3:0] read_r_buffer_rdport_adr;
wire [281:0] read_r_buffer_rdport_dat_r;
wire read_r_buffer_rdport_re;
wire [4:0] read_r_buffer_level1;
wire [1:0] read_r_buffer_fifo_in_payload_resp;
wire [255:0] read_r_buffer_fifo_in_payload_data;
wire [19:0] read_r_buffer_fifo_in_param_id;
wire read_r_buffer_fifo_in_param_dest;
wire read_r_buffer_fifo_in_param_user;
wire read_r_buffer_fifo_in_first;
wire read_r_buffer_fifo_in_last;
wire [1:0] read_r_buffer_fifo_out_payload_resp;
wire [255:0] read_r_buffer_fifo_out_payload_data;
wire [19:0] read_r_buffer_fifo_out_param_id;
wire read_r_buffer_fifo_out_param_dest;
wire read_r_buffer_fifo_out_param_user;
wire read_r_buffer_fifo_out_first;
wire read_r_buffer_fifo_out_last;
wire read_r_buffer_queue;
wire read_r_buffer_dequeue;
reg [4:0] read_r_buffer_level2 = 5'd0;
wire read_id_buffer_sink_valid;
wire read_id_buffer_sink_ready;
reg read_id_buffer_sink_first = 1'd0;
wire read_id_buffer_sink_last;
wire [19:0] read_id_buffer_sink_payload_id;
wire read_id_buffer_source_valid;
wire read_id_buffer_source_ready;
wire read_id_buffer_source_first;
wire read_id_buffer_source_last;
wire [19:0] read_id_buffer_source_payload_id;
wire read_id_buffer_syncfifo_we;
wire read_id_buffer_syncfifo_writable;
wire read_id_buffer_syncfifo_re;
wire read_id_buffer_syncfifo_readable;
wire [21:0] read_id_buffer_syncfifo_din;
wire [21:0] read_id_buffer_syncfifo_dout;
reg [4:0] read_id_buffer_level = 5'd0;
reg read_id_buffer_replace = 1'd0;
reg [3:0] read_id_buffer_produce = 4'd0;
reg [3:0] read_id_buffer_consume = 4'd0;
reg [3:0] read_id_buffer_wrport_adr;
wire read_id_buffer_wrport_we;
wire [21:0] read_id_buffer_wrport_dat_w;
wire read_id_buffer_do_read;
wire [3:0] read_id_buffer_rdport_adr;
wire [21:0] read_id_buffer_rdport_dat_r;
wire [19:0] read_id_buffer_fifo_in_payload_id;
wire read_id_buffer_fifo_in_first;
wire read_id_buffer_fifo_in_last;
wire [19:0] read_id_buffer_fifo_out_payload_id;
wire read_id_buffer_fifo_out_first;
wire read_id_buffer_fifo_out_last;
reg [1:0] request;
reg grant = 1'd0;
wire ce;
wire wsel_syncfifo_we;
wire wsel_syncfifo_writable;
wire wsel_syncfifo_re;
wire wsel_syncfifo_readable;
wire wsel_syncfifo_din;
wire wsel_syncfifo_dout;
reg [4:0] wsel_level = 5'd0;
reg wsel_replace = 1'd0;
reg [4:0] wsel_produce = 5'd0;
reg [4:0] wsel_consume = 5'd0;
reg [4:0] wsel_wrport_adr;
wire wsel_wrport_we;
wire wsel_wrport_dat_w;
wire wsel_do_read;
wire [4:0] wsel_rdport_adr;
wire wsel_rdport_dat_r;
wire rsel_syncfifo_we;
wire rsel_syncfifo_writable;
wire rsel_syncfifo_re;
wire rsel_syncfifo_readable;
wire rsel_syncfifo_din;
wire rsel_syncfifo_dout;
reg [4:0] rsel_level = 5'd0;
reg rsel_replace = 1'd0;
reg [4:0] rsel_produce = 5'd0;
reg [4:0] rsel_consume = 5'd0;
reg [4:0] rsel_wrport_adr;
wire rsel_wrport_we;
wire rsel_wrport_dat_w;
wire rsel_do_read;
wire [4:0] rsel_rdport_adr;
wire rsel_rdport_dat_r;
reg [1:0] refresher_state = 2'd0;
reg [1:0] refresher_next_state;
reg [3:0] bankmachine0_state = 4'd0;
reg [3:0] bankmachine0_next_state;
reg [3:0] bankmachine1_state = 4'd0;
reg [3:0] bankmachine1_next_state;
reg [3:0] bankmachine2_state = 4'd0;
reg [3:0] bankmachine2_next_state;
reg [3:0] bankmachine3_state = 4'd0;
reg [3:0] bankmachine3_next_state;
reg [3:0] bankmachine4_state = 4'd0;
reg [3:0] bankmachine4_next_state;
reg [3:0] bankmachine5_state = 4'd0;
reg [3:0] bankmachine5_next_state;
reg [3:0] bankmachine6_state = 4'd0;
reg [3:0] bankmachine6_next_state;
reg [3:0] bankmachine7_state = 4'd0;
reg [3:0] bankmachine7_next_state;
reg [3:0] bankmachine8_state = 4'd0;
reg [3:0] bankmachine8_next_state;
reg [3:0] bankmachine9_state = 4'd0;
reg [3:0] bankmachine9_next_state;
reg [3:0] bankmachine10_state = 4'd0;
reg [3:0] bankmachine10_next_state;
reg [3:0] bankmachine11_state = 4'd0;
reg [3:0] bankmachine11_next_state;
reg [3:0] bankmachine12_state = 4'd0;
reg [3:0] bankmachine12_next_state;
reg [3:0] bankmachine13_state = 4'd0;
reg [3:0] bankmachine13_next_state;
reg [3:0] bankmachine14_state = 4'd0;
reg [3:0] bankmachine14_next_state;
reg [3:0] bankmachine15_state = 4'd0;
reg [3:0] bankmachine15_next_state;
reg [2:0] multiplexer_state = 3'd0;
reg [2:0] multiplexer_next_state;
wire roundrobin0_request;
wire roundrobin0_grant;
wire roundrobin0_ce;
wire roundrobin1_request;
wire roundrobin1_grant;
wire roundrobin1_ce;
wire roundrobin2_request;
wire roundrobin2_grant;
wire roundrobin2_ce;
wire roundrobin3_request;
wire roundrobin3_grant;
wire roundrobin3_ce;
wire roundrobin4_request;
wire roundrobin4_grant;
wire roundrobin4_ce;
wire roundrobin5_request;
wire roundrobin5_grant;
wire roundrobin5_ce;
wire roundrobin6_request;
wire roundrobin6_grant;
wire roundrobin6_ce;
wire roundrobin7_request;
wire roundrobin7_grant;
wire roundrobin7_ce;
wire roundrobin8_request;
wire roundrobin8_grant;
wire roundrobin8_ce;
wire roundrobin9_request;
wire roundrobin9_grant;
wire roundrobin9_ce;
wire roundrobin10_request;
wire roundrobin10_grant;
wire roundrobin10_ce;
wire roundrobin11_request;
wire roundrobin11_grant;
wire roundrobin11_ce;
wire roundrobin12_request;
wire roundrobin12_grant;
wire roundrobin12_ce;
wire roundrobin13_request;
wire roundrobin13_grant;
wire roundrobin13_ce;
wire roundrobin14_request;
wire roundrobin14_grant;
wire roundrobin14_ce;
wire roundrobin15_request;
wire roundrobin15_grant;
wire roundrobin15_ce;
reg locked0 = 1'd0;
reg locked1 = 1'd0;
reg locked2 = 1'd0;
reg locked3 = 1'd0;
reg locked4 = 1'd0;
reg locked5 = 1'd0;
reg locked6 = 1'd0;
reg locked7 = 1'd0;
reg locked8 = 1'd0;
reg locked9 = 1'd0;
reg locked10 = 1'd0;
reg locked11 = 1'd0;
reg locked12 = 1'd0;
reg locked13 = 1'd0;
reg locked14 = 1'd0;
reg locked15 = 1'd0;
reg new_master_wdata_ready0 = 1'd0;
reg new_master_wdata_ready1 = 1'd0;
reg new_master_wdata_ready2 = 1'd0;
reg new_master_rdata_valid0 = 1'd0;
reg new_master_rdata_valid1 = 1'd0;
reg new_master_rdata_valid2 = 1'd0;
reg new_master_rdata_valid3 = 1'd0;
reg new_master_rdata_valid4 = 1'd0;
reg new_master_rdata_valid5 = 1'd0;
reg new_master_rdata_valid6 = 1'd0;
reg new_master_rdata_valid7 = 1'd0;
reg new_master_rdata_valid8 = 1'd0;
reg rhs_self0;
reg [14:0] rhs_self1;
reg [3:0] rhs_self2;
reg rhs_self3;
reg rhs_self4;
reg rhs_self5;
reg t_self0;
reg t_self1;
reg t_self2;
reg rhs_self6;
reg [14:0] rhs_self7;
reg [3:0] rhs_self8;
reg rhs_self9;
reg rhs_self10;
reg rhs_self11;
reg t_self3;
reg t_self4;
reg t_self5;
reg [21:0] rhs_self12;
reg rhs_self13;
reg rhs_self14;
reg [21:0] rhs_self15;
reg rhs_self16;
reg rhs_self17;
reg [21:0] rhs_self18;
reg rhs_self19;
reg rhs_self20;
reg [21:0] rhs_self21;
reg rhs_self22;
reg rhs_self23;
reg [21:0] rhs_self24;
reg rhs_self25;
reg rhs_self26;
reg [21:0] rhs_self27;
reg rhs_self28;
reg rhs_self29;
reg [21:0] rhs_self30;
reg rhs_self31;
reg rhs_self32;
reg [21:0] rhs_self33;
reg rhs_self34;
reg rhs_self35;
reg [21:0] rhs_self36;
reg rhs_self37;
reg rhs_self38;
reg [21:0] rhs_self39;
reg rhs_self40;
reg rhs_self41;
reg [21:0] rhs_self42;
reg rhs_self43;
reg rhs_self44;
reg [21:0] rhs_self45;
reg rhs_self46;
reg rhs_self47;
reg [21:0] rhs_self48;
reg rhs_self49;
reg rhs_self50;
reg [21:0] rhs_self51;
reg rhs_self52;
reg rhs_self53;
reg [21:0] rhs_self54;
reg rhs_self55;
reg rhs_self56;
reg [21:0] rhs_self57;
reg rhs_self58;
reg rhs_self59;
reg [3:0] self0;
reg [14:0] self1;
reg self2;
reg self3;
reg self4;
reg self5;
reg self6;
reg [3:0] self7;
reg [14:0] self8;
reg self9;
reg self10;
reg self11;
reg self12;
reg self13;
reg [3:0] self14;
reg [14:0] self15;
reg self16;
reg self17;
reg self18;
reg self19;
reg self20;
reg [3:0] self21;
reg [14:0] self22;
reg self23;
reg self24;
reg self25;
reg self26;
reg self27;

// synthesis translate_off
reg dummy_s;
initial dummy_s <= 1'd0;
// synthesis translate_on

assign p_cmd_valid = n_cmd_valid;
assign n_cmd_ready = p_cmd_ready;
assign p_cmd_payload_we = n_cmd_payload_we;
assign p_cmd_payload_addr = n_cmd_payload_addr[26:1];
assign p_cmd_last = n_cmd_last;
assign wsel_syncfifo_din = n_cmd_payload_addr[0];
assign wsel_syncfifo_we = ((n_cmd_valid & n_cmd_ready) & n_cmd_payload_we);
assign wsel_syncfifo_re = p_wdata_ready;
assign rsel_syncfifo_din = n_cmd_payload_addr[0];
assign rsel_syncfifo_we = ((n_cmd_valid & n_cmd_ready) & (~n_cmd_payload_we));
assign rsel_syncfifo_re = p_rdata_valid;
assign p_wdata_valid = n_wdata_valid;
assign n_wdata_ready = p_wdata_ready;
assign p_wdata_payload_data = {2{n_wdata_payload_data}};
assign p_wdata_payload_we = (wsel_syncfifo_dout ? {n_wdata_payload_we, {32{1'd0}}} : n_wdata_payload_we);
assign n_rdata_valid = p_rdata_valid;
assign p_rdata_ready = n_rdata_ready;
assign n_rdata_payload_data = (rsel_syncfifo_dout ? p_rdata_payload_data[511:256] : p_rdata_payload_data[255:0]);
assign dfi_address = {ctrl_dfi_p3_address, ctrl_dfi_p2_address, ctrl_dfi_p1_address, ctrl_dfi_p0_address};
assign dfi_bank = {ctrl_dfi_p3_bank, ctrl_dfi_p2_bank, ctrl_dfi_p1_bank, ctrl_dfi_p0_bank};
assign dfi_cas_n = {ctrl_dfi_p3_cas_n, ctrl_dfi_p2_cas_n, ctrl_dfi_p1_cas_n, ctrl_dfi_p0_cas_n};
assign dfi_ras_n = {ctrl_dfi_p3_ras_n, ctrl_dfi_p2_ras_n, ctrl_dfi_p1_ras_n, ctrl_dfi_p0_ras_n};
assign dfi_we_n = {ctrl_dfi_p3_we_n, ctrl_dfi_p2_we_n, ctrl_dfi_p1_we_n, ctrl_dfi_p0_we_n};
assign dfi_cs_n = {ctrl_dfi_p3_cs_n, ctrl_dfi_p2_cs_n, ctrl_dfi_p1_cs_n, ctrl_dfi_p0_cs_n};
assign dfi_cke = {ctrl_dfi_p3_cke, ctrl_dfi_p2_cke, ctrl_dfi_p1_cke, ctrl_dfi_p0_cke};
assign dfi_odt = {ctrl_dfi_p3_odt, ctrl_dfi_p2_odt, ctrl_dfi_p1_odt, ctrl_dfi_p0_odt};
assign dfi_reset_n = {ctrl_dfi_p3_reset_n, ctrl_dfi_p2_reset_n, ctrl_dfi_p1_reset_n, ctrl_dfi_p0_reset_n};
assign dfi_wrdata = {ctrl_dfi_p3_wrdata, ctrl_dfi_p2_wrdata, ctrl_dfi_p1_wrdata, ctrl_dfi_p0_wrdata};
assign dfi_wrdata_en = {ctrl_dfi_p3_wrdata_en, ctrl_dfi_p2_wrdata_en, ctrl_dfi_p1_wrdata_en, ctrl_dfi_p0_wrdata_en};
assign dfi_wrdata_mask = {ctrl_dfi_p3_wrdata_mask, ctrl_dfi_p2_wrdata_mask, ctrl_dfi_p1_wrdata_mask, ctrl_dfi_p0_wrdata_mask};
assign dfi_rddata_en = {ctrl_dfi_p3_rddata_en, ctrl_dfi_p2_rddata_en, ctrl_dfi_p1_rddata_en, ctrl_dfi_p0_rddata_en};
assign {ctrl_dfi_p3_rddata, ctrl_dfi_p2_rddata, ctrl_dfi_p1_rddata, ctrl_dfi_p0_rddata} = dfi_rddata;
assign ctrl_bankmachine0_req_valid = ctrl_interface_bank0_valid;
assign ctrl_interface_bank0_ready = ctrl_bankmachine0_req_ready;
assign ctrl_bankmachine0_req_we = ctrl_interface_bank0_we;
assign ctrl_bankmachine0_req_addr = ctrl_interface_bank0_addr;
assign ctrl_interface_bank0_lock = ctrl_bankmachine0_req_lock;
assign ctrl_interface_bank0_wdata_ready = ctrl_bankmachine0_req_wdata_ready;
assign ctrl_interface_bank0_rdata_valid = ctrl_bankmachine0_req_rdata_valid;
assign ctrl_bankmachine1_req_valid = ctrl_interface_bank1_valid;
assign ctrl_interface_bank1_ready = ctrl_bankmachine1_req_ready;
assign ctrl_bankmachine1_req_we = ctrl_interface_bank1_we;
assign ctrl_bankmachine1_req_addr = ctrl_interface_bank1_addr;
assign ctrl_interface_bank1_lock = ctrl_bankmachine1_req_lock;
assign ctrl_interface_bank1_wdata_ready = ctrl_bankmachine1_req_wdata_ready;
assign ctrl_interface_bank1_rdata_valid = ctrl_bankmachine1_req_rdata_valid;
assign ctrl_bankmachine2_req_valid = ctrl_interface_bank2_valid;
assign ctrl_interface_bank2_ready = ctrl_bankmachine2_req_ready;
assign ctrl_bankmachine2_req_we = ctrl_interface_bank2_we;
assign ctrl_bankmachine2_req_addr = ctrl_interface_bank2_addr;
assign ctrl_interface_bank2_lock = ctrl_bankmachine2_req_lock;
assign ctrl_interface_bank2_wdata_ready = ctrl_bankmachine2_req_wdata_ready;
assign ctrl_interface_bank2_rdata_valid = ctrl_bankmachine2_req_rdata_valid;
assign ctrl_bankmachine3_req_valid = ctrl_interface_bank3_valid;
assign ctrl_interface_bank3_ready = ctrl_bankmachine3_req_ready;
assign ctrl_bankmachine3_req_we = ctrl_interface_bank3_we;
assign ctrl_bankmachine3_req_addr = ctrl_interface_bank3_addr;
assign ctrl_interface_bank3_lock = ctrl_bankmachine3_req_lock;
assign ctrl_interface_bank3_wdata_ready = ctrl_bankmachine3_req_wdata_ready;
assign ctrl_interface_bank3_rdata_valid = ctrl_bankmachine3_req_rdata_valid;
assign ctrl_bankmachine4_req_valid = ctrl_interface_bank4_valid;
assign ctrl_interface_bank4_ready = ctrl_bankmachine4_req_ready;
assign ctrl_bankmachine4_req_we = ctrl_interface_bank4_we;
assign ctrl_bankmachine4_req_addr = ctrl_interface_bank4_addr;
assign ctrl_interface_bank4_lock = ctrl_bankmachine4_req_lock;
assign ctrl_interface_bank4_wdata_ready = ctrl_bankmachine4_req_wdata_ready;
assign ctrl_interface_bank4_rdata_valid = ctrl_bankmachine4_req_rdata_valid;
assign ctrl_bankmachine5_req_valid = ctrl_interface_bank5_valid;
assign ctrl_interface_bank5_ready = ctrl_bankmachine5_req_ready;
assign ctrl_bankmachine5_req_we = ctrl_interface_bank5_we;
assign ctrl_bankmachine5_req_addr = ctrl_interface_bank5_addr;
assign ctrl_interface_bank5_lock = ctrl_bankmachine5_req_lock;
assign ctrl_interface_bank5_wdata_ready = ctrl_bankmachine5_req_wdata_ready;
assign ctrl_interface_bank5_rdata_valid = ctrl_bankmachine5_req_rdata_valid;
assign ctrl_bankmachine6_req_valid = ctrl_interface_bank6_valid;
assign ctrl_interface_bank6_ready = ctrl_bankmachine6_req_ready;
assign ctrl_bankmachine6_req_we = ctrl_interface_bank6_we;
assign ctrl_bankmachine6_req_addr = ctrl_interface_bank6_addr;
assign ctrl_interface_bank6_lock = ctrl_bankmachine6_req_lock;
assign ctrl_interface_bank6_wdata_ready = ctrl_bankmachine6_req_wdata_ready;
assign ctrl_interface_bank6_rdata_valid = ctrl_bankmachine6_req_rdata_valid;
assign ctrl_bankmachine7_req_valid = ctrl_interface_bank7_valid;
assign ctrl_interface_bank7_ready = ctrl_bankmachine7_req_ready;
assign ctrl_bankmachine7_req_we = ctrl_interface_bank7_we;
assign ctrl_bankmachine7_req_addr = ctrl_interface_bank7_addr;
assign ctrl_interface_bank7_lock = ctrl_bankmachine7_req_lock;
assign ctrl_interface_bank7_wdata_ready = ctrl_bankmachine7_req_wdata_ready;
assign ctrl_interface_bank7_rdata_valid = ctrl_bankmachine7_req_rdata_valid;
assign ctrl_bankmachine8_req_valid = ctrl_interface_bank8_valid;
assign ctrl_interface_bank8_ready = ctrl_bankmachine8_req_ready;
assign ctrl_bankmachine8_req_we = ctrl_interface_bank8_we;
assign ctrl_bankmachine8_req_addr = ctrl_interface_bank8_addr;
assign ctrl_interface_bank8_lock = ctrl_bankmachine8_req_lock;
assign ctrl_interface_bank8_wdata_ready = ctrl_bankmachine8_req_wdata_ready;
assign ctrl_interface_bank8_rdata_valid = ctrl_bankmachine8_req_rdata_valid;
assign ctrl_bankmachine9_req_valid = ctrl_interface_bank9_valid;
assign ctrl_interface_bank9_ready = ctrl_bankmachine9_req_ready;
assign ctrl_bankmachine9_req_we = ctrl_interface_bank9_we;
assign ctrl_bankmachine9_req_addr = ctrl_interface_bank9_addr;
assign ctrl_interface_bank9_lock = ctrl_bankmachine9_req_lock;
assign ctrl_interface_bank9_wdata_ready = ctrl_bankmachine9_req_wdata_ready;
assign ctrl_interface_bank9_rdata_valid = ctrl_bankmachine9_req_rdata_valid;
assign ctrl_bankmachine10_req_valid = ctrl_interface_bank10_valid;
assign ctrl_interface_bank10_ready = ctrl_bankmachine10_req_ready;
assign ctrl_bankmachine10_req_we = ctrl_interface_bank10_we;
assign ctrl_bankmachine10_req_addr = ctrl_interface_bank10_addr;
assign ctrl_interface_bank10_lock = ctrl_bankmachine10_req_lock;
assign ctrl_interface_bank10_wdata_ready = ctrl_bankmachine10_req_wdata_ready;
assign ctrl_interface_bank10_rdata_valid = ctrl_bankmachine10_req_rdata_valid;
assign ctrl_bankmachine11_req_valid = ctrl_interface_bank11_valid;
assign ctrl_interface_bank11_ready = ctrl_bankmachine11_req_ready;
assign ctrl_bankmachine11_req_we = ctrl_interface_bank11_we;
assign ctrl_bankmachine11_req_addr = ctrl_interface_bank11_addr;
assign ctrl_interface_bank11_lock = ctrl_bankmachine11_req_lock;
assign ctrl_interface_bank11_wdata_ready = ctrl_bankmachine11_req_wdata_ready;
assign ctrl_interface_bank11_rdata_valid = ctrl_bankmachine11_req_rdata_valid;
assign ctrl_bankmachine12_req_valid = ctrl_interface_bank12_valid;
assign ctrl_interface_bank12_ready = ctrl_bankmachine12_req_ready;
assign ctrl_bankmachine12_req_we = ctrl_interface_bank12_we;
assign ctrl_bankmachine12_req_addr = ctrl_interface_bank12_addr;
assign ctrl_interface_bank12_lock = ctrl_bankmachine12_req_lock;
assign ctrl_interface_bank12_wdata_ready = ctrl_bankmachine12_req_wdata_ready;
assign ctrl_interface_bank12_rdata_valid = ctrl_bankmachine12_req_rdata_valid;
assign ctrl_bankmachine13_req_valid = ctrl_interface_bank13_valid;
assign ctrl_interface_bank13_ready = ctrl_bankmachine13_req_ready;
assign ctrl_bankmachine13_req_we = ctrl_interface_bank13_we;
assign ctrl_bankmachine13_req_addr = ctrl_interface_bank13_addr;
assign ctrl_interface_bank13_lock = ctrl_bankmachine13_req_lock;
assign ctrl_interface_bank13_wdata_ready = ctrl_bankmachine13_req_wdata_ready;
assign ctrl_interface_bank13_rdata_valid = ctrl_bankmachine13_req_rdata_valid;
assign ctrl_bankmachine14_req_valid = ctrl_interface_bank14_valid;
assign ctrl_interface_bank14_ready = ctrl_bankmachine14_req_ready;
assign ctrl_bankmachine14_req_we = ctrl_interface_bank14_we;
assign ctrl_bankmachine14_req_addr = ctrl_interface_bank14_addr;
assign ctrl_interface_bank14_lock = ctrl_bankmachine14_req_lock;
assign ctrl_interface_bank14_wdata_ready = ctrl_bankmachine14_req_wdata_ready;
assign ctrl_interface_bank14_rdata_valid = ctrl_bankmachine14_req_rdata_valid;
assign ctrl_bankmachine15_req_valid = ctrl_interface_bank15_valid;
assign ctrl_interface_bank15_ready = ctrl_bankmachine15_req_ready;
assign ctrl_bankmachine15_req_we = ctrl_interface_bank15_we;
assign ctrl_bankmachine15_req_addr = ctrl_interface_bank15_addr;
assign ctrl_interface_bank15_lock = ctrl_bankmachine15_req_lock;
assign ctrl_interface_bank15_wdata_ready = ctrl_bankmachine15_req_wdata_ready;
assign ctrl_interface_bank15_rdata_valid = ctrl_bankmachine15_req_rdata_valid;
assign ctrl_timer_wait = (~ctrl_timer_done0);
assign ctrl_postponer_req_i = ctrl_timer_done0;
assign ctrl_wants_refresh = ctrl_postponer_req_o;
assign ctrl_zqcs_timer_wait = (~ctrl_zqcs_executer_done);
assign ctrl_timer_done1 = (ctrl_timer_count1 == 1'd0);
assign ctrl_timer_done0 = ctrl_timer_done1;
assign ctrl_timer_count0 = ctrl_timer_count1;
assign ctrl_sequencer_start1 = (ctrl_sequencer_start0 | (ctrl_sequencer_count != 1'd0));
assign ctrl_sequencer_done0 = (ctrl_sequencer_done1 & (ctrl_sequencer_count == 1'd0));
assign ctrl_zqcs_timer_done1 = (ctrl_zqcs_timer_count1 == 1'd0);
assign ctrl_zqcs_timer_done0 = ctrl_zqcs_timer_done1;
assign ctrl_zqcs_timer_count0 = ctrl_zqcs_timer_count1;

// synthesis translate_off
reg dummy_d;
// synthesis translate_on
always @(*) begin
	ctrl_cmd_valid <= 1'd0;
	ctrl_cmd_last <= 1'd0;
	ctrl_sequencer_start0 <= 1'd0;
	ctrl_zqcs_executer_start <= 1'd0;
	refresher_next_state <= 2'd0;
	refresher_next_state <= refresher_state;
	case (refresher_state)
		1'd1: begin
			ctrl_cmd_valid <= 1'd1;
			if (ctrl_cmd_ready) begin
				ctrl_sequencer_start0 <= 1'd1;
				refresher_next_state <= 2'd2;
			end
		end
		2'd2: begin
			ctrl_cmd_valid <= 1'd1;
			if (ctrl_sequencer_done0) begin
				if (ctrl_wants_zqcs) begin
					ctrl_zqcs_executer_start <= 1'd1;
					refresher_next_state <= 2'd3;
				end else begin
					ctrl_cmd_valid <= 1'd0;
					ctrl_cmd_last <= 1'd1;
					refresher_next_state <= 1'd0;
				end
			end
		end
		2'd3: begin
			ctrl_cmd_valid <= 1'd1;
			if (ctrl_zqcs_executer_done) begin
				ctrl_cmd_valid <= 1'd0;
				ctrl_cmd_last <= 1'd1;
				refresher_next_state <= 1'd0;
			end
		end
		default: begin
			if (1'd1) begin
				if (ctrl_wants_refresh) begin
					refresher_next_state <= 1'd1;
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine0_sink_valid = ctrl_bankmachine0_req_valid;
assign ctrl_bankmachine0_req_ready = ctrl_bankmachine0_sink_ready;
assign ctrl_bankmachine0_sink_payload_we = ctrl_bankmachine0_req_we;
assign ctrl_bankmachine0_sink_payload_addr = ctrl_bankmachine0_req_addr;
assign ctrl_bankmachine0_sink_sink_valid = ctrl_bankmachine0_source_valid;
assign ctrl_bankmachine0_source_ready = ctrl_bankmachine0_sink_sink_ready;
assign ctrl_bankmachine0_sink_sink_first = ctrl_bankmachine0_source_first;
assign ctrl_bankmachine0_sink_sink_last = ctrl_bankmachine0_source_last;
assign ctrl_bankmachine0_sink_sink_payload_we = ctrl_bankmachine0_source_payload_we;
assign ctrl_bankmachine0_sink_sink_payload_addr = ctrl_bankmachine0_source_payload_addr;
assign ctrl_bankmachine0_source_source_ready = (ctrl_bankmachine0_req_wdata_ready | ctrl_bankmachine0_req_rdata_valid);
assign ctrl_bankmachine0_req_lock = (ctrl_bankmachine0_source_valid | ctrl_bankmachine0_source_source_valid);
assign ctrl_bankmachine0_row_hit = (ctrl_bankmachine0_row == ctrl_bankmachine0_source_source_payload_addr[21:7]);
assign ctrl_bankmachine0_cmd_payload_ba = 1'd0;

// synthesis translate_off
reg dummy_d_1;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine0_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine0_row_col_n_addr_sel) begin
		ctrl_bankmachine0_cmd_payload_a <= ctrl_bankmachine0_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine0_cmd_payload_a <= ((ctrl_bankmachine0_auto_precharge <<< 4'd10) | {ctrl_bankmachine0_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_1 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine0_twtpcon_valid = ((ctrl_bankmachine0_cmd_valid & ctrl_bankmachine0_cmd_ready) & ctrl_bankmachine0_cmd_payload_is_write);
assign ctrl_bankmachine0_trccon_valid = ((ctrl_bankmachine0_cmd_valid & ctrl_bankmachine0_cmd_ready) & ctrl_bankmachine0_row_open);
assign ctrl_bankmachine0_trascon_valid = ((ctrl_bankmachine0_cmd_valid & ctrl_bankmachine0_cmd_ready) & ctrl_bankmachine0_row_open);
assign ctrl_bankmachine0_trtpcon_valid = ((ctrl_bankmachine0_cmd_valid & ctrl_bankmachine0_cmd_ready) & ctrl_bankmachine0_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_2;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine0_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine0_source_valid & ctrl_bankmachine0_source_source_valid)) begin
		if ((ctrl_bankmachine0_source_payload_addr[21:7] != ctrl_bankmachine0_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine0_auto_precharge <= (ctrl_bankmachine0_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_2 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine0_syncfifo0_din = {ctrl_bankmachine0_fifo_in_last, ctrl_bankmachine0_fifo_in_first, ctrl_bankmachine0_fifo_in_payload_addr, ctrl_bankmachine0_fifo_in_payload_we};
assign {ctrl_bankmachine0_fifo_out_last, ctrl_bankmachine0_fifo_out_first, ctrl_bankmachine0_fifo_out_payload_addr, ctrl_bankmachine0_fifo_out_payload_we} = ctrl_bankmachine0_syncfifo0_dout;
assign ctrl_bankmachine0_sink_ready = ctrl_bankmachine0_syncfifo0_writable;
assign ctrl_bankmachine0_syncfifo0_we = ctrl_bankmachine0_sink_valid;
assign ctrl_bankmachine0_fifo_in_first = ctrl_bankmachine0_sink_first;
assign ctrl_bankmachine0_fifo_in_last = ctrl_bankmachine0_sink_last;
assign ctrl_bankmachine0_fifo_in_payload_we = ctrl_bankmachine0_sink_payload_we;
assign ctrl_bankmachine0_fifo_in_payload_addr = ctrl_bankmachine0_sink_payload_addr;
assign ctrl_bankmachine0_source_valid = ctrl_bankmachine0_syncfifo0_readable;
assign ctrl_bankmachine0_source_first = ctrl_bankmachine0_fifo_out_first;
assign ctrl_bankmachine0_source_last = ctrl_bankmachine0_fifo_out_last;
assign ctrl_bankmachine0_source_payload_we = ctrl_bankmachine0_fifo_out_payload_we;
assign ctrl_bankmachine0_source_payload_addr = ctrl_bankmachine0_fifo_out_payload_addr;
assign ctrl_bankmachine0_syncfifo0_re = ctrl_bankmachine0_source_ready;

// synthesis translate_off
reg dummy_d_3;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine0_wrport_adr <= 3'd0;
	if (ctrl_bankmachine0_replace) begin
		ctrl_bankmachine0_wrport_adr <= (ctrl_bankmachine0_produce - 1'd1);
	end else begin
		ctrl_bankmachine0_wrport_adr <= ctrl_bankmachine0_produce;
	end
// synthesis translate_off
	dummy_d_3 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine0_wrport_dat_w = ctrl_bankmachine0_syncfifo0_din;
assign ctrl_bankmachine0_wrport_we = (ctrl_bankmachine0_syncfifo0_we & (ctrl_bankmachine0_syncfifo0_writable | ctrl_bankmachine0_replace));
assign ctrl_bankmachine0_do_read = (ctrl_bankmachine0_syncfifo0_readable & ctrl_bankmachine0_syncfifo0_re);
assign ctrl_bankmachine0_rdport_adr = ctrl_bankmachine0_consume;
assign ctrl_bankmachine0_syncfifo0_dout = ctrl_bankmachine0_rdport_dat_r;
assign ctrl_bankmachine0_syncfifo0_writable = (ctrl_bankmachine0_level != 4'd8);
assign ctrl_bankmachine0_syncfifo0_readable = (ctrl_bankmachine0_level != 1'd0);
assign ctrl_bankmachine0_pipe_valid_sink_ready = ((~ctrl_bankmachine0_pipe_valid_source_valid) | ctrl_bankmachine0_pipe_valid_source_ready);
assign ctrl_bankmachine0_pipe_valid_sink_valid = ctrl_bankmachine0_sink_sink_valid;
assign ctrl_bankmachine0_sink_sink_ready = ctrl_bankmachine0_pipe_valid_sink_ready;
assign ctrl_bankmachine0_pipe_valid_sink_first = ctrl_bankmachine0_sink_sink_first;
assign ctrl_bankmachine0_pipe_valid_sink_last = ctrl_bankmachine0_sink_sink_last;
assign ctrl_bankmachine0_pipe_valid_sink_payload_we = ctrl_bankmachine0_sink_sink_payload_we;
assign ctrl_bankmachine0_pipe_valid_sink_payload_addr = ctrl_bankmachine0_sink_sink_payload_addr;
assign ctrl_bankmachine0_source_source_valid = ctrl_bankmachine0_pipe_valid_source_valid;
assign ctrl_bankmachine0_pipe_valid_source_ready = ctrl_bankmachine0_source_source_ready;
assign ctrl_bankmachine0_source_source_first = ctrl_bankmachine0_pipe_valid_source_first;
assign ctrl_bankmachine0_source_source_last = ctrl_bankmachine0_pipe_valid_source_last;
assign ctrl_bankmachine0_source_source_payload_we = ctrl_bankmachine0_pipe_valid_source_payload_we;
assign ctrl_bankmachine0_source_source_payload_addr = ctrl_bankmachine0_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_4;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine0_req_wdata_ready <= 1'd0;
	ctrl_bankmachine0_req_rdata_valid <= 1'd0;
	ctrl_bankmachine0_refresh_gnt <= 1'd0;
	ctrl_bankmachine0_cmd_valid <= 1'd0;
	ctrl_bankmachine0_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine0_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine0_cmd_payload_we <= 1'd0;
	ctrl_bankmachine0_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine0_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine0_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine0_row_open <= 1'd0;
	ctrl_bankmachine0_row_close <= 1'd0;
	ctrl_bankmachine0_row_col_n_addr_sel <= 1'd0;
	bankmachine0_next_state <= 4'd0;
	bankmachine0_next_state <= bankmachine0_state;
	case (bankmachine0_state)
		1'd1: begin
			if (((ctrl_bankmachine0_twtpcon_ready & ctrl_bankmachine0_trtpcon_ready) & ctrl_bankmachine0_trascon_ready)) begin
				ctrl_bankmachine0_cmd_valid <= 1'd1;
				if (ctrl_bankmachine0_cmd_ready) begin
					bankmachine0_next_state <= 3'd5;
				end
				ctrl_bankmachine0_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine0_cmd_payload_we <= 1'd1;
				ctrl_bankmachine0_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine0_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine0_twtpcon_ready & ctrl_bankmachine0_trtpcon_ready) & ctrl_bankmachine0_trascon_ready)) begin
				bankmachine0_next_state <= 3'd5;
			end
			ctrl_bankmachine0_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine0_trccon_ready) begin
				ctrl_bankmachine0_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine0_row_open <= 1'd1;
				ctrl_bankmachine0_cmd_valid <= 1'd1;
				ctrl_bankmachine0_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine0_cmd_ready) begin
					bankmachine0_next_state <= 4'd8;
				end
				ctrl_bankmachine0_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine0_twtpcon_ready & ctrl_bankmachine0_trtpcon_ready) & ctrl_bankmachine0_trascon_ready)) begin
				ctrl_bankmachine0_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine0_row_close <= 1'd1;
			ctrl_bankmachine0_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine0_refresh_req)) begin
				bankmachine0_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine0_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine0_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine0_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine0_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine0_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine0_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine0_refresh_req) begin
				bankmachine0_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine0_source_source_valid) begin
					if (ctrl_bankmachine0_row_opened) begin
						if (ctrl_bankmachine0_row_hit) begin
							ctrl_bankmachine0_cmd_valid <= 1'd1;
							if (ctrl_bankmachine0_source_source_payload_we) begin
								ctrl_bankmachine0_req_wdata_ready <= ctrl_bankmachine0_cmd_ready;
								ctrl_bankmachine0_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine0_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine0_req_rdata_valid <= ctrl_bankmachine0_cmd_ready;
								ctrl_bankmachine0_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine0_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine0_cmd_ready & ctrl_bankmachine0_auto_precharge)) begin
								bankmachine0_next_state <= 2'd2;
							end
						end else begin
							bankmachine0_next_state <= 1'd1;
						end
					end else begin
						bankmachine0_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_4 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine1_sink_valid = ctrl_bankmachine1_req_valid;
assign ctrl_bankmachine1_req_ready = ctrl_bankmachine1_sink_ready;
assign ctrl_bankmachine1_sink_payload_we = ctrl_bankmachine1_req_we;
assign ctrl_bankmachine1_sink_payload_addr = ctrl_bankmachine1_req_addr;
assign ctrl_bankmachine1_sink_sink_valid = ctrl_bankmachine1_source_valid;
assign ctrl_bankmachine1_source_ready = ctrl_bankmachine1_sink_sink_ready;
assign ctrl_bankmachine1_sink_sink_first = ctrl_bankmachine1_source_first;
assign ctrl_bankmachine1_sink_sink_last = ctrl_bankmachine1_source_last;
assign ctrl_bankmachine1_sink_sink_payload_we = ctrl_bankmachine1_source_payload_we;
assign ctrl_bankmachine1_sink_sink_payload_addr = ctrl_bankmachine1_source_payload_addr;
assign ctrl_bankmachine1_source_source_ready = (ctrl_bankmachine1_req_wdata_ready | ctrl_bankmachine1_req_rdata_valid);
assign ctrl_bankmachine1_req_lock = (ctrl_bankmachine1_source_valid | ctrl_bankmachine1_source_source_valid);
assign ctrl_bankmachine1_row_hit = (ctrl_bankmachine1_row == ctrl_bankmachine1_source_source_payload_addr[21:7]);
assign ctrl_bankmachine1_cmd_payload_ba = 1'd1;

// synthesis translate_off
reg dummy_d_5;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine1_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine1_row_col_n_addr_sel) begin
		ctrl_bankmachine1_cmd_payload_a <= ctrl_bankmachine1_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine1_cmd_payload_a <= ((ctrl_bankmachine1_auto_precharge <<< 4'd10) | {ctrl_bankmachine1_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_5 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine1_twtpcon_valid = ((ctrl_bankmachine1_cmd_valid & ctrl_bankmachine1_cmd_ready) & ctrl_bankmachine1_cmd_payload_is_write);
assign ctrl_bankmachine1_trccon_valid = ((ctrl_bankmachine1_cmd_valid & ctrl_bankmachine1_cmd_ready) & ctrl_bankmachine1_row_open);
assign ctrl_bankmachine1_trascon_valid = ((ctrl_bankmachine1_cmd_valid & ctrl_bankmachine1_cmd_ready) & ctrl_bankmachine1_row_open);
assign ctrl_bankmachine1_trtpcon_valid = ((ctrl_bankmachine1_cmd_valid & ctrl_bankmachine1_cmd_ready) & ctrl_bankmachine1_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_6;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine1_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine1_source_valid & ctrl_bankmachine1_source_source_valid)) begin
		if ((ctrl_bankmachine1_source_payload_addr[21:7] != ctrl_bankmachine1_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine1_auto_precharge <= (ctrl_bankmachine1_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_6 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine1_syncfifo1_din = {ctrl_bankmachine1_fifo_in_last, ctrl_bankmachine1_fifo_in_first, ctrl_bankmachine1_fifo_in_payload_addr, ctrl_bankmachine1_fifo_in_payload_we};
assign {ctrl_bankmachine1_fifo_out_last, ctrl_bankmachine1_fifo_out_first, ctrl_bankmachine1_fifo_out_payload_addr, ctrl_bankmachine1_fifo_out_payload_we} = ctrl_bankmachine1_syncfifo1_dout;
assign ctrl_bankmachine1_sink_ready = ctrl_bankmachine1_syncfifo1_writable;
assign ctrl_bankmachine1_syncfifo1_we = ctrl_bankmachine1_sink_valid;
assign ctrl_bankmachine1_fifo_in_first = ctrl_bankmachine1_sink_first;
assign ctrl_bankmachine1_fifo_in_last = ctrl_bankmachine1_sink_last;
assign ctrl_bankmachine1_fifo_in_payload_we = ctrl_bankmachine1_sink_payload_we;
assign ctrl_bankmachine1_fifo_in_payload_addr = ctrl_bankmachine1_sink_payload_addr;
assign ctrl_bankmachine1_source_valid = ctrl_bankmachine1_syncfifo1_readable;
assign ctrl_bankmachine1_source_first = ctrl_bankmachine1_fifo_out_first;
assign ctrl_bankmachine1_source_last = ctrl_bankmachine1_fifo_out_last;
assign ctrl_bankmachine1_source_payload_we = ctrl_bankmachine1_fifo_out_payload_we;
assign ctrl_bankmachine1_source_payload_addr = ctrl_bankmachine1_fifo_out_payload_addr;
assign ctrl_bankmachine1_syncfifo1_re = ctrl_bankmachine1_source_ready;

// synthesis translate_off
reg dummy_d_7;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine1_wrport_adr <= 3'd0;
	if (ctrl_bankmachine1_replace) begin
		ctrl_bankmachine1_wrport_adr <= (ctrl_bankmachine1_produce - 1'd1);
	end else begin
		ctrl_bankmachine1_wrport_adr <= ctrl_bankmachine1_produce;
	end
// synthesis translate_off
	dummy_d_7 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine1_wrport_dat_w = ctrl_bankmachine1_syncfifo1_din;
assign ctrl_bankmachine1_wrport_we = (ctrl_bankmachine1_syncfifo1_we & (ctrl_bankmachine1_syncfifo1_writable | ctrl_bankmachine1_replace));
assign ctrl_bankmachine1_do_read = (ctrl_bankmachine1_syncfifo1_readable & ctrl_bankmachine1_syncfifo1_re);
assign ctrl_bankmachine1_rdport_adr = ctrl_bankmachine1_consume;
assign ctrl_bankmachine1_syncfifo1_dout = ctrl_bankmachine1_rdport_dat_r;
assign ctrl_bankmachine1_syncfifo1_writable = (ctrl_bankmachine1_level != 4'd8);
assign ctrl_bankmachine1_syncfifo1_readable = (ctrl_bankmachine1_level != 1'd0);
assign ctrl_bankmachine1_pipe_valid_sink_ready = ((~ctrl_bankmachine1_pipe_valid_source_valid) | ctrl_bankmachine1_pipe_valid_source_ready);
assign ctrl_bankmachine1_pipe_valid_sink_valid = ctrl_bankmachine1_sink_sink_valid;
assign ctrl_bankmachine1_sink_sink_ready = ctrl_bankmachine1_pipe_valid_sink_ready;
assign ctrl_bankmachine1_pipe_valid_sink_first = ctrl_bankmachine1_sink_sink_first;
assign ctrl_bankmachine1_pipe_valid_sink_last = ctrl_bankmachine1_sink_sink_last;
assign ctrl_bankmachine1_pipe_valid_sink_payload_we = ctrl_bankmachine1_sink_sink_payload_we;
assign ctrl_bankmachine1_pipe_valid_sink_payload_addr = ctrl_bankmachine1_sink_sink_payload_addr;
assign ctrl_bankmachine1_source_source_valid = ctrl_bankmachine1_pipe_valid_source_valid;
assign ctrl_bankmachine1_pipe_valid_source_ready = ctrl_bankmachine1_source_source_ready;
assign ctrl_bankmachine1_source_source_first = ctrl_bankmachine1_pipe_valid_source_first;
assign ctrl_bankmachine1_source_source_last = ctrl_bankmachine1_pipe_valid_source_last;
assign ctrl_bankmachine1_source_source_payload_we = ctrl_bankmachine1_pipe_valid_source_payload_we;
assign ctrl_bankmachine1_source_source_payload_addr = ctrl_bankmachine1_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_8;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine1_req_wdata_ready <= 1'd0;
	ctrl_bankmachine1_req_rdata_valid <= 1'd0;
	ctrl_bankmachine1_refresh_gnt <= 1'd0;
	ctrl_bankmachine1_cmd_valid <= 1'd0;
	ctrl_bankmachine1_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine1_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine1_cmd_payload_we <= 1'd0;
	ctrl_bankmachine1_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine1_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine1_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine1_row_open <= 1'd0;
	ctrl_bankmachine1_row_close <= 1'd0;
	ctrl_bankmachine1_row_col_n_addr_sel <= 1'd0;
	bankmachine1_next_state <= 4'd0;
	bankmachine1_next_state <= bankmachine1_state;
	case (bankmachine1_state)
		1'd1: begin
			if (((ctrl_bankmachine1_twtpcon_ready & ctrl_bankmachine1_trtpcon_ready) & ctrl_bankmachine1_trascon_ready)) begin
				ctrl_bankmachine1_cmd_valid <= 1'd1;
				if (ctrl_bankmachine1_cmd_ready) begin
					bankmachine1_next_state <= 3'd5;
				end
				ctrl_bankmachine1_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine1_cmd_payload_we <= 1'd1;
				ctrl_bankmachine1_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine1_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine1_twtpcon_ready & ctrl_bankmachine1_trtpcon_ready) & ctrl_bankmachine1_trascon_ready)) begin
				bankmachine1_next_state <= 3'd5;
			end
			ctrl_bankmachine1_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine1_trccon_ready) begin
				ctrl_bankmachine1_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine1_row_open <= 1'd1;
				ctrl_bankmachine1_cmd_valid <= 1'd1;
				ctrl_bankmachine1_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine1_cmd_ready) begin
					bankmachine1_next_state <= 4'd8;
				end
				ctrl_bankmachine1_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine1_twtpcon_ready & ctrl_bankmachine1_trtpcon_ready) & ctrl_bankmachine1_trascon_ready)) begin
				ctrl_bankmachine1_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine1_row_close <= 1'd1;
			ctrl_bankmachine1_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine1_refresh_req)) begin
				bankmachine1_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine1_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine1_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine1_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine1_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine1_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine1_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine1_refresh_req) begin
				bankmachine1_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine1_source_source_valid) begin
					if (ctrl_bankmachine1_row_opened) begin
						if (ctrl_bankmachine1_row_hit) begin
							ctrl_bankmachine1_cmd_valid <= 1'd1;
							if (ctrl_bankmachine1_source_source_payload_we) begin
								ctrl_bankmachine1_req_wdata_ready <= ctrl_bankmachine1_cmd_ready;
								ctrl_bankmachine1_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine1_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine1_req_rdata_valid <= ctrl_bankmachine1_cmd_ready;
								ctrl_bankmachine1_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine1_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine1_cmd_ready & ctrl_bankmachine1_auto_precharge)) begin
								bankmachine1_next_state <= 2'd2;
							end
						end else begin
							bankmachine1_next_state <= 1'd1;
						end
					end else begin
						bankmachine1_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_8 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine2_sink_valid = ctrl_bankmachine2_req_valid;
assign ctrl_bankmachine2_req_ready = ctrl_bankmachine2_sink_ready;
assign ctrl_bankmachine2_sink_payload_we = ctrl_bankmachine2_req_we;
assign ctrl_bankmachine2_sink_payload_addr = ctrl_bankmachine2_req_addr;
assign ctrl_bankmachine2_sink_sink_valid = ctrl_bankmachine2_source_valid;
assign ctrl_bankmachine2_source_ready = ctrl_bankmachine2_sink_sink_ready;
assign ctrl_bankmachine2_sink_sink_first = ctrl_bankmachine2_source_first;
assign ctrl_bankmachine2_sink_sink_last = ctrl_bankmachine2_source_last;
assign ctrl_bankmachine2_sink_sink_payload_we = ctrl_bankmachine2_source_payload_we;
assign ctrl_bankmachine2_sink_sink_payload_addr = ctrl_bankmachine2_source_payload_addr;
assign ctrl_bankmachine2_source_source_ready = (ctrl_bankmachine2_req_wdata_ready | ctrl_bankmachine2_req_rdata_valid);
assign ctrl_bankmachine2_req_lock = (ctrl_bankmachine2_source_valid | ctrl_bankmachine2_source_source_valid);
assign ctrl_bankmachine2_row_hit = (ctrl_bankmachine2_row == ctrl_bankmachine2_source_source_payload_addr[21:7]);
assign ctrl_bankmachine2_cmd_payload_ba = 2'd2;

// synthesis translate_off
reg dummy_d_9;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine2_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine2_row_col_n_addr_sel) begin
		ctrl_bankmachine2_cmd_payload_a <= ctrl_bankmachine2_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine2_cmd_payload_a <= ((ctrl_bankmachine2_auto_precharge <<< 4'd10) | {ctrl_bankmachine2_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_9 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine2_twtpcon_valid = ((ctrl_bankmachine2_cmd_valid & ctrl_bankmachine2_cmd_ready) & ctrl_bankmachine2_cmd_payload_is_write);
assign ctrl_bankmachine2_trccon_valid = ((ctrl_bankmachine2_cmd_valid & ctrl_bankmachine2_cmd_ready) & ctrl_bankmachine2_row_open);
assign ctrl_bankmachine2_trascon_valid = ((ctrl_bankmachine2_cmd_valid & ctrl_bankmachine2_cmd_ready) & ctrl_bankmachine2_row_open);
assign ctrl_bankmachine2_trtpcon_valid = ((ctrl_bankmachine2_cmd_valid & ctrl_bankmachine2_cmd_ready) & ctrl_bankmachine2_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_10;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine2_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine2_source_valid & ctrl_bankmachine2_source_source_valid)) begin
		if ((ctrl_bankmachine2_source_payload_addr[21:7] != ctrl_bankmachine2_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine2_auto_precharge <= (ctrl_bankmachine2_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_10 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine2_syncfifo2_din = {ctrl_bankmachine2_fifo_in_last, ctrl_bankmachine2_fifo_in_first, ctrl_bankmachine2_fifo_in_payload_addr, ctrl_bankmachine2_fifo_in_payload_we};
assign {ctrl_bankmachine2_fifo_out_last, ctrl_bankmachine2_fifo_out_first, ctrl_bankmachine2_fifo_out_payload_addr, ctrl_bankmachine2_fifo_out_payload_we} = ctrl_bankmachine2_syncfifo2_dout;
assign ctrl_bankmachine2_sink_ready = ctrl_bankmachine2_syncfifo2_writable;
assign ctrl_bankmachine2_syncfifo2_we = ctrl_bankmachine2_sink_valid;
assign ctrl_bankmachine2_fifo_in_first = ctrl_bankmachine2_sink_first;
assign ctrl_bankmachine2_fifo_in_last = ctrl_bankmachine2_sink_last;
assign ctrl_bankmachine2_fifo_in_payload_we = ctrl_bankmachine2_sink_payload_we;
assign ctrl_bankmachine2_fifo_in_payload_addr = ctrl_bankmachine2_sink_payload_addr;
assign ctrl_bankmachine2_source_valid = ctrl_bankmachine2_syncfifo2_readable;
assign ctrl_bankmachine2_source_first = ctrl_bankmachine2_fifo_out_first;
assign ctrl_bankmachine2_source_last = ctrl_bankmachine2_fifo_out_last;
assign ctrl_bankmachine2_source_payload_we = ctrl_bankmachine2_fifo_out_payload_we;
assign ctrl_bankmachine2_source_payload_addr = ctrl_bankmachine2_fifo_out_payload_addr;
assign ctrl_bankmachine2_syncfifo2_re = ctrl_bankmachine2_source_ready;

// synthesis translate_off
reg dummy_d_11;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine2_wrport_adr <= 3'd0;
	if (ctrl_bankmachine2_replace) begin
		ctrl_bankmachine2_wrport_adr <= (ctrl_bankmachine2_produce - 1'd1);
	end else begin
		ctrl_bankmachine2_wrport_adr <= ctrl_bankmachine2_produce;
	end
// synthesis translate_off
	dummy_d_11 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine2_wrport_dat_w = ctrl_bankmachine2_syncfifo2_din;
assign ctrl_bankmachine2_wrport_we = (ctrl_bankmachine2_syncfifo2_we & (ctrl_bankmachine2_syncfifo2_writable | ctrl_bankmachine2_replace));
assign ctrl_bankmachine2_do_read = (ctrl_bankmachine2_syncfifo2_readable & ctrl_bankmachine2_syncfifo2_re);
assign ctrl_bankmachine2_rdport_adr = ctrl_bankmachine2_consume;
assign ctrl_bankmachine2_syncfifo2_dout = ctrl_bankmachine2_rdport_dat_r;
assign ctrl_bankmachine2_syncfifo2_writable = (ctrl_bankmachine2_level != 4'd8);
assign ctrl_bankmachine2_syncfifo2_readable = (ctrl_bankmachine2_level != 1'd0);
assign ctrl_bankmachine2_pipe_valid_sink_ready = ((~ctrl_bankmachine2_pipe_valid_source_valid) | ctrl_bankmachine2_pipe_valid_source_ready);
assign ctrl_bankmachine2_pipe_valid_sink_valid = ctrl_bankmachine2_sink_sink_valid;
assign ctrl_bankmachine2_sink_sink_ready = ctrl_bankmachine2_pipe_valid_sink_ready;
assign ctrl_bankmachine2_pipe_valid_sink_first = ctrl_bankmachine2_sink_sink_first;
assign ctrl_bankmachine2_pipe_valid_sink_last = ctrl_bankmachine2_sink_sink_last;
assign ctrl_bankmachine2_pipe_valid_sink_payload_we = ctrl_bankmachine2_sink_sink_payload_we;
assign ctrl_bankmachine2_pipe_valid_sink_payload_addr = ctrl_bankmachine2_sink_sink_payload_addr;
assign ctrl_bankmachine2_source_source_valid = ctrl_bankmachine2_pipe_valid_source_valid;
assign ctrl_bankmachine2_pipe_valid_source_ready = ctrl_bankmachine2_source_source_ready;
assign ctrl_bankmachine2_source_source_first = ctrl_bankmachine2_pipe_valid_source_first;
assign ctrl_bankmachine2_source_source_last = ctrl_bankmachine2_pipe_valid_source_last;
assign ctrl_bankmachine2_source_source_payload_we = ctrl_bankmachine2_pipe_valid_source_payload_we;
assign ctrl_bankmachine2_source_source_payload_addr = ctrl_bankmachine2_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_12;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine2_req_wdata_ready <= 1'd0;
	ctrl_bankmachine2_req_rdata_valid <= 1'd0;
	ctrl_bankmachine2_refresh_gnt <= 1'd0;
	ctrl_bankmachine2_cmd_valid <= 1'd0;
	ctrl_bankmachine2_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine2_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine2_cmd_payload_we <= 1'd0;
	ctrl_bankmachine2_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine2_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine2_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine2_row_open <= 1'd0;
	ctrl_bankmachine2_row_close <= 1'd0;
	ctrl_bankmachine2_row_col_n_addr_sel <= 1'd0;
	bankmachine2_next_state <= 4'd0;
	bankmachine2_next_state <= bankmachine2_state;
	case (bankmachine2_state)
		1'd1: begin
			if (((ctrl_bankmachine2_twtpcon_ready & ctrl_bankmachine2_trtpcon_ready) & ctrl_bankmachine2_trascon_ready)) begin
				ctrl_bankmachine2_cmd_valid <= 1'd1;
				if (ctrl_bankmachine2_cmd_ready) begin
					bankmachine2_next_state <= 3'd5;
				end
				ctrl_bankmachine2_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine2_cmd_payload_we <= 1'd1;
				ctrl_bankmachine2_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine2_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine2_twtpcon_ready & ctrl_bankmachine2_trtpcon_ready) & ctrl_bankmachine2_trascon_ready)) begin
				bankmachine2_next_state <= 3'd5;
			end
			ctrl_bankmachine2_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine2_trccon_ready) begin
				ctrl_bankmachine2_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine2_row_open <= 1'd1;
				ctrl_bankmachine2_cmd_valid <= 1'd1;
				ctrl_bankmachine2_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine2_cmd_ready) begin
					bankmachine2_next_state <= 4'd8;
				end
				ctrl_bankmachine2_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine2_twtpcon_ready & ctrl_bankmachine2_trtpcon_ready) & ctrl_bankmachine2_trascon_ready)) begin
				ctrl_bankmachine2_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine2_row_close <= 1'd1;
			ctrl_bankmachine2_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine2_refresh_req)) begin
				bankmachine2_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine2_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine2_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine2_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine2_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine2_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine2_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine2_refresh_req) begin
				bankmachine2_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine2_source_source_valid) begin
					if (ctrl_bankmachine2_row_opened) begin
						if (ctrl_bankmachine2_row_hit) begin
							ctrl_bankmachine2_cmd_valid <= 1'd1;
							if (ctrl_bankmachine2_source_source_payload_we) begin
								ctrl_bankmachine2_req_wdata_ready <= ctrl_bankmachine2_cmd_ready;
								ctrl_bankmachine2_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine2_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine2_req_rdata_valid <= ctrl_bankmachine2_cmd_ready;
								ctrl_bankmachine2_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine2_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine2_cmd_ready & ctrl_bankmachine2_auto_precharge)) begin
								bankmachine2_next_state <= 2'd2;
							end
						end else begin
							bankmachine2_next_state <= 1'd1;
						end
					end else begin
						bankmachine2_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_12 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine3_sink_valid = ctrl_bankmachine3_req_valid;
assign ctrl_bankmachine3_req_ready = ctrl_bankmachine3_sink_ready;
assign ctrl_bankmachine3_sink_payload_we = ctrl_bankmachine3_req_we;
assign ctrl_bankmachine3_sink_payload_addr = ctrl_bankmachine3_req_addr;
assign ctrl_bankmachine3_sink_sink_valid = ctrl_bankmachine3_source_valid;
assign ctrl_bankmachine3_source_ready = ctrl_bankmachine3_sink_sink_ready;
assign ctrl_bankmachine3_sink_sink_first = ctrl_bankmachine3_source_first;
assign ctrl_bankmachine3_sink_sink_last = ctrl_bankmachine3_source_last;
assign ctrl_bankmachine3_sink_sink_payload_we = ctrl_bankmachine3_source_payload_we;
assign ctrl_bankmachine3_sink_sink_payload_addr = ctrl_bankmachine3_source_payload_addr;
assign ctrl_bankmachine3_source_source_ready = (ctrl_bankmachine3_req_wdata_ready | ctrl_bankmachine3_req_rdata_valid);
assign ctrl_bankmachine3_req_lock = (ctrl_bankmachine3_source_valid | ctrl_bankmachine3_source_source_valid);
assign ctrl_bankmachine3_row_hit = (ctrl_bankmachine3_row == ctrl_bankmachine3_source_source_payload_addr[21:7]);
assign ctrl_bankmachine3_cmd_payload_ba = 2'd3;

// synthesis translate_off
reg dummy_d_13;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine3_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine3_row_col_n_addr_sel) begin
		ctrl_bankmachine3_cmd_payload_a <= ctrl_bankmachine3_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine3_cmd_payload_a <= ((ctrl_bankmachine3_auto_precharge <<< 4'd10) | {ctrl_bankmachine3_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_13 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine3_twtpcon_valid = ((ctrl_bankmachine3_cmd_valid & ctrl_bankmachine3_cmd_ready) & ctrl_bankmachine3_cmd_payload_is_write);
assign ctrl_bankmachine3_trccon_valid = ((ctrl_bankmachine3_cmd_valid & ctrl_bankmachine3_cmd_ready) & ctrl_bankmachine3_row_open);
assign ctrl_bankmachine3_trascon_valid = ((ctrl_bankmachine3_cmd_valid & ctrl_bankmachine3_cmd_ready) & ctrl_bankmachine3_row_open);
assign ctrl_bankmachine3_trtpcon_valid = ((ctrl_bankmachine3_cmd_valid & ctrl_bankmachine3_cmd_ready) & ctrl_bankmachine3_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_14;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine3_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine3_source_valid & ctrl_bankmachine3_source_source_valid)) begin
		if ((ctrl_bankmachine3_source_payload_addr[21:7] != ctrl_bankmachine3_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine3_auto_precharge <= (ctrl_bankmachine3_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_14 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine3_syncfifo3_din = {ctrl_bankmachine3_fifo_in_last, ctrl_bankmachine3_fifo_in_first, ctrl_bankmachine3_fifo_in_payload_addr, ctrl_bankmachine3_fifo_in_payload_we};
assign {ctrl_bankmachine3_fifo_out_last, ctrl_bankmachine3_fifo_out_first, ctrl_bankmachine3_fifo_out_payload_addr, ctrl_bankmachine3_fifo_out_payload_we} = ctrl_bankmachine3_syncfifo3_dout;
assign ctrl_bankmachine3_sink_ready = ctrl_bankmachine3_syncfifo3_writable;
assign ctrl_bankmachine3_syncfifo3_we = ctrl_bankmachine3_sink_valid;
assign ctrl_bankmachine3_fifo_in_first = ctrl_bankmachine3_sink_first;
assign ctrl_bankmachine3_fifo_in_last = ctrl_bankmachine3_sink_last;
assign ctrl_bankmachine3_fifo_in_payload_we = ctrl_bankmachine3_sink_payload_we;
assign ctrl_bankmachine3_fifo_in_payload_addr = ctrl_bankmachine3_sink_payload_addr;
assign ctrl_bankmachine3_source_valid = ctrl_bankmachine3_syncfifo3_readable;
assign ctrl_bankmachine3_source_first = ctrl_bankmachine3_fifo_out_first;
assign ctrl_bankmachine3_source_last = ctrl_bankmachine3_fifo_out_last;
assign ctrl_bankmachine3_source_payload_we = ctrl_bankmachine3_fifo_out_payload_we;
assign ctrl_bankmachine3_source_payload_addr = ctrl_bankmachine3_fifo_out_payload_addr;
assign ctrl_bankmachine3_syncfifo3_re = ctrl_bankmachine3_source_ready;

// synthesis translate_off
reg dummy_d_15;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine3_wrport_adr <= 3'd0;
	if (ctrl_bankmachine3_replace) begin
		ctrl_bankmachine3_wrport_adr <= (ctrl_bankmachine3_produce - 1'd1);
	end else begin
		ctrl_bankmachine3_wrport_adr <= ctrl_bankmachine3_produce;
	end
// synthesis translate_off
	dummy_d_15 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine3_wrport_dat_w = ctrl_bankmachine3_syncfifo3_din;
assign ctrl_bankmachine3_wrport_we = (ctrl_bankmachine3_syncfifo3_we & (ctrl_bankmachine3_syncfifo3_writable | ctrl_bankmachine3_replace));
assign ctrl_bankmachine3_do_read = (ctrl_bankmachine3_syncfifo3_readable & ctrl_bankmachine3_syncfifo3_re);
assign ctrl_bankmachine3_rdport_adr = ctrl_bankmachine3_consume;
assign ctrl_bankmachine3_syncfifo3_dout = ctrl_bankmachine3_rdport_dat_r;
assign ctrl_bankmachine3_syncfifo3_writable = (ctrl_bankmachine3_level != 4'd8);
assign ctrl_bankmachine3_syncfifo3_readable = (ctrl_bankmachine3_level != 1'd0);
assign ctrl_bankmachine3_pipe_valid_sink_ready = ((~ctrl_bankmachine3_pipe_valid_source_valid) | ctrl_bankmachine3_pipe_valid_source_ready);
assign ctrl_bankmachine3_pipe_valid_sink_valid = ctrl_bankmachine3_sink_sink_valid;
assign ctrl_bankmachine3_sink_sink_ready = ctrl_bankmachine3_pipe_valid_sink_ready;
assign ctrl_bankmachine3_pipe_valid_sink_first = ctrl_bankmachine3_sink_sink_first;
assign ctrl_bankmachine3_pipe_valid_sink_last = ctrl_bankmachine3_sink_sink_last;
assign ctrl_bankmachine3_pipe_valid_sink_payload_we = ctrl_bankmachine3_sink_sink_payload_we;
assign ctrl_bankmachine3_pipe_valid_sink_payload_addr = ctrl_bankmachine3_sink_sink_payload_addr;
assign ctrl_bankmachine3_source_source_valid = ctrl_bankmachine3_pipe_valid_source_valid;
assign ctrl_bankmachine3_pipe_valid_source_ready = ctrl_bankmachine3_source_source_ready;
assign ctrl_bankmachine3_source_source_first = ctrl_bankmachine3_pipe_valid_source_first;
assign ctrl_bankmachine3_source_source_last = ctrl_bankmachine3_pipe_valid_source_last;
assign ctrl_bankmachine3_source_source_payload_we = ctrl_bankmachine3_pipe_valid_source_payload_we;
assign ctrl_bankmachine3_source_source_payload_addr = ctrl_bankmachine3_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_16;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine3_req_wdata_ready <= 1'd0;
	ctrl_bankmachine3_req_rdata_valid <= 1'd0;
	ctrl_bankmachine3_refresh_gnt <= 1'd0;
	ctrl_bankmachine3_cmd_valid <= 1'd0;
	ctrl_bankmachine3_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine3_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine3_cmd_payload_we <= 1'd0;
	ctrl_bankmachine3_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine3_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine3_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine3_row_open <= 1'd0;
	ctrl_bankmachine3_row_close <= 1'd0;
	ctrl_bankmachine3_row_col_n_addr_sel <= 1'd0;
	bankmachine3_next_state <= 4'd0;
	bankmachine3_next_state <= bankmachine3_state;
	case (bankmachine3_state)
		1'd1: begin
			if (((ctrl_bankmachine3_twtpcon_ready & ctrl_bankmachine3_trtpcon_ready) & ctrl_bankmachine3_trascon_ready)) begin
				ctrl_bankmachine3_cmd_valid <= 1'd1;
				if (ctrl_bankmachine3_cmd_ready) begin
					bankmachine3_next_state <= 3'd5;
				end
				ctrl_bankmachine3_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine3_cmd_payload_we <= 1'd1;
				ctrl_bankmachine3_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine3_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine3_twtpcon_ready & ctrl_bankmachine3_trtpcon_ready) & ctrl_bankmachine3_trascon_ready)) begin
				bankmachine3_next_state <= 3'd5;
			end
			ctrl_bankmachine3_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine3_trccon_ready) begin
				ctrl_bankmachine3_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine3_row_open <= 1'd1;
				ctrl_bankmachine3_cmd_valid <= 1'd1;
				ctrl_bankmachine3_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine3_cmd_ready) begin
					bankmachine3_next_state <= 4'd8;
				end
				ctrl_bankmachine3_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine3_twtpcon_ready & ctrl_bankmachine3_trtpcon_ready) & ctrl_bankmachine3_trascon_ready)) begin
				ctrl_bankmachine3_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine3_row_close <= 1'd1;
			ctrl_bankmachine3_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine3_refresh_req)) begin
				bankmachine3_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine3_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine3_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine3_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine3_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine3_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine3_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine3_refresh_req) begin
				bankmachine3_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine3_source_source_valid) begin
					if (ctrl_bankmachine3_row_opened) begin
						if (ctrl_bankmachine3_row_hit) begin
							ctrl_bankmachine3_cmd_valid <= 1'd1;
							if (ctrl_bankmachine3_source_source_payload_we) begin
								ctrl_bankmachine3_req_wdata_ready <= ctrl_bankmachine3_cmd_ready;
								ctrl_bankmachine3_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine3_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine3_req_rdata_valid <= ctrl_bankmachine3_cmd_ready;
								ctrl_bankmachine3_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine3_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine3_cmd_ready & ctrl_bankmachine3_auto_precharge)) begin
								bankmachine3_next_state <= 2'd2;
							end
						end else begin
							bankmachine3_next_state <= 1'd1;
						end
					end else begin
						bankmachine3_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_16 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine4_sink_valid = ctrl_bankmachine4_req_valid;
assign ctrl_bankmachine4_req_ready = ctrl_bankmachine4_sink_ready;
assign ctrl_bankmachine4_sink_payload_we = ctrl_bankmachine4_req_we;
assign ctrl_bankmachine4_sink_payload_addr = ctrl_bankmachine4_req_addr;
assign ctrl_bankmachine4_sink_sink_valid = ctrl_bankmachine4_source_valid;
assign ctrl_bankmachine4_source_ready = ctrl_bankmachine4_sink_sink_ready;
assign ctrl_bankmachine4_sink_sink_first = ctrl_bankmachine4_source_first;
assign ctrl_bankmachine4_sink_sink_last = ctrl_bankmachine4_source_last;
assign ctrl_bankmachine4_sink_sink_payload_we = ctrl_bankmachine4_source_payload_we;
assign ctrl_bankmachine4_sink_sink_payload_addr = ctrl_bankmachine4_source_payload_addr;
assign ctrl_bankmachine4_source_source_ready = (ctrl_bankmachine4_req_wdata_ready | ctrl_bankmachine4_req_rdata_valid);
assign ctrl_bankmachine4_req_lock = (ctrl_bankmachine4_source_valid | ctrl_bankmachine4_source_source_valid);
assign ctrl_bankmachine4_row_hit = (ctrl_bankmachine4_row == ctrl_bankmachine4_source_source_payload_addr[21:7]);
assign ctrl_bankmachine4_cmd_payload_ba = 3'd4;

// synthesis translate_off
reg dummy_d_17;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine4_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine4_row_col_n_addr_sel) begin
		ctrl_bankmachine4_cmd_payload_a <= ctrl_bankmachine4_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine4_cmd_payload_a <= ((ctrl_bankmachine4_auto_precharge <<< 4'd10) | {ctrl_bankmachine4_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_17 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine4_twtpcon_valid = ((ctrl_bankmachine4_cmd_valid & ctrl_bankmachine4_cmd_ready) & ctrl_bankmachine4_cmd_payload_is_write);
assign ctrl_bankmachine4_trccon_valid = ((ctrl_bankmachine4_cmd_valid & ctrl_bankmachine4_cmd_ready) & ctrl_bankmachine4_row_open);
assign ctrl_bankmachine4_trascon_valid = ((ctrl_bankmachine4_cmd_valid & ctrl_bankmachine4_cmd_ready) & ctrl_bankmachine4_row_open);
assign ctrl_bankmachine4_trtpcon_valid = ((ctrl_bankmachine4_cmd_valid & ctrl_bankmachine4_cmd_ready) & ctrl_bankmachine4_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_18;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine4_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine4_source_valid & ctrl_bankmachine4_source_source_valid)) begin
		if ((ctrl_bankmachine4_source_payload_addr[21:7] != ctrl_bankmachine4_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine4_auto_precharge <= (ctrl_bankmachine4_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_18 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine4_syncfifo4_din = {ctrl_bankmachine4_fifo_in_last, ctrl_bankmachine4_fifo_in_first, ctrl_bankmachine4_fifo_in_payload_addr, ctrl_bankmachine4_fifo_in_payload_we};
assign {ctrl_bankmachine4_fifo_out_last, ctrl_bankmachine4_fifo_out_first, ctrl_bankmachine4_fifo_out_payload_addr, ctrl_bankmachine4_fifo_out_payload_we} = ctrl_bankmachine4_syncfifo4_dout;
assign ctrl_bankmachine4_sink_ready = ctrl_bankmachine4_syncfifo4_writable;
assign ctrl_bankmachine4_syncfifo4_we = ctrl_bankmachine4_sink_valid;
assign ctrl_bankmachine4_fifo_in_first = ctrl_bankmachine4_sink_first;
assign ctrl_bankmachine4_fifo_in_last = ctrl_bankmachine4_sink_last;
assign ctrl_bankmachine4_fifo_in_payload_we = ctrl_bankmachine4_sink_payload_we;
assign ctrl_bankmachine4_fifo_in_payload_addr = ctrl_bankmachine4_sink_payload_addr;
assign ctrl_bankmachine4_source_valid = ctrl_bankmachine4_syncfifo4_readable;
assign ctrl_bankmachine4_source_first = ctrl_bankmachine4_fifo_out_first;
assign ctrl_bankmachine4_source_last = ctrl_bankmachine4_fifo_out_last;
assign ctrl_bankmachine4_source_payload_we = ctrl_bankmachine4_fifo_out_payload_we;
assign ctrl_bankmachine4_source_payload_addr = ctrl_bankmachine4_fifo_out_payload_addr;
assign ctrl_bankmachine4_syncfifo4_re = ctrl_bankmachine4_source_ready;

// synthesis translate_off
reg dummy_d_19;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine4_wrport_adr <= 3'd0;
	if (ctrl_bankmachine4_replace) begin
		ctrl_bankmachine4_wrport_adr <= (ctrl_bankmachine4_produce - 1'd1);
	end else begin
		ctrl_bankmachine4_wrport_adr <= ctrl_bankmachine4_produce;
	end
// synthesis translate_off
	dummy_d_19 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine4_wrport_dat_w = ctrl_bankmachine4_syncfifo4_din;
assign ctrl_bankmachine4_wrport_we = (ctrl_bankmachine4_syncfifo4_we & (ctrl_bankmachine4_syncfifo4_writable | ctrl_bankmachine4_replace));
assign ctrl_bankmachine4_do_read = (ctrl_bankmachine4_syncfifo4_readable & ctrl_bankmachine4_syncfifo4_re);
assign ctrl_bankmachine4_rdport_adr = ctrl_bankmachine4_consume;
assign ctrl_bankmachine4_syncfifo4_dout = ctrl_bankmachine4_rdport_dat_r;
assign ctrl_bankmachine4_syncfifo4_writable = (ctrl_bankmachine4_level != 4'd8);
assign ctrl_bankmachine4_syncfifo4_readable = (ctrl_bankmachine4_level != 1'd0);
assign ctrl_bankmachine4_pipe_valid_sink_ready = ((~ctrl_bankmachine4_pipe_valid_source_valid) | ctrl_bankmachine4_pipe_valid_source_ready);
assign ctrl_bankmachine4_pipe_valid_sink_valid = ctrl_bankmachine4_sink_sink_valid;
assign ctrl_bankmachine4_sink_sink_ready = ctrl_bankmachine4_pipe_valid_sink_ready;
assign ctrl_bankmachine4_pipe_valid_sink_first = ctrl_bankmachine4_sink_sink_first;
assign ctrl_bankmachine4_pipe_valid_sink_last = ctrl_bankmachine4_sink_sink_last;
assign ctrl_bankmachine4_pipe_valid_sink_payload_we = ctrl_bankmachine4_sink_sink_payload_we;
assign ctrl_bankmachine4_pipe_valid_sink_payload_addr = ctrl_bankmachine4_sink_sink_payload_addr;
assign ctrl_bankmachine4_source_source_valid = ctrl_bankmachine4_pipe_valid_source_valid;
assign ctrl_bankmachine4_pipe_valid_source_ready = ctrl_bankmachine4_source_source_ready;
assign ctrl_bankmachine4_source_source_first = ctrl_bankmachine4_pipe_valid_source_first;
assign ctrl_bankmachine4_source_source_last = ctrl_bankmachine4_pipe_valid_source_last;
assign ctrl_bankmachine4_source_source_payload_we = ctrl_bankmachine4_pipe_valid_source_payload_we;
assign ctrl_bankmachine4_source_source_payload_addr = ctrl_bankmachine4_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_20;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine4_req_wdata_ready <= 1'd0;
	ctrl_bankmachine4_req_rdata_valid <= 1'd0;
	ctrl_bankmachine4_refresh_gnt <= 1'd0;
	ctrl_bankmachine4_cmd_valid <= 1'd0;
	ctrl_bankmachine4_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine4_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine4_cmd_payload_we <= 1'd0;
	ctrl_bankmachine4_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine4_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine4_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine4_row_open <= 1'd0;
	ctrl_bankmachine4_row_close <= 1'd0;
	ctrl_bankmachine4_row_col_n_addr_sel <= 1'd0;
	bankmachine4_next_state <= 4'd0;
	bankmachine4_next_state <= bankmachine4_state;
	case (bankmachine4_state)
		1'd1: begin
			if (((ctrl_bankmachine4_twtpcon_ready & ctrl_bankmachine4_trtpcon_ready) & ctrl_bankmachine4_trascon_ready)) begin
				ctrl_bankmachine4_cmd_valid <= 1'd1;
				if (ctrl_bankmachine4_cmd_ready) begin
					bankmachine4_next_state <= 3'd5;
				end
				ctrl_bankmachine4_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine4_cmd_payload_we <= 1'd1;
				ctrl_bankmachine4_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine4_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine4_twtpcon_ready & ctrl_bankmachine4_trtpcon_ready) & ctrl_bankmachine4_trascon_ready)) begin
				bankmachine4_next_state <= 3'd5;
			end
			ctrl_bankmachine4_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine4_trccon_ready) begin
				ctrl_bankmachine4_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine4_row_open <= 1'd1;
				ctrl_bankmachine4_cmd_valid <= 1'd1;
				ctrl_bankmachine4_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine4_cmd_ready) begin
					bankmachine4_next_state <= 4'd8;
				end
				ctrl_bankmachine4_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine4_twtpcon_ready & ctrl_bankmachine4_trtpcon_ready) & ctrl_bankmachine4_trascon_ready)) begin
				ctrl_bankmachine4_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine4_row_close <= 1'd1;
			ctrl_bankmachine4_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine4_refresh_req)) begin
				bankmachine4_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine4_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine4_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine4_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine4_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine4_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine4_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine4_refresh_req) begin
				bankmachine4_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine4_source_source_valid) begin
					if (ctrl_bankmachine4_row_opened) begin
						if (ctrl_bankmachine4_row_hit) begin
							ctrl_bankmachine4_cmd_valid <= 1'd1;
							if (ctrl_bankmachine4_source_source_payload_we) begin
								ctrl_bankmachine4_req_wdata_ready <= ctrl_bankmachine4_cmd_ready;
								ctrl_bankmachine4_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine4_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine4_req_rdata_valid <= ctrl_bankmachine4_cmd_ready;
								ctrl_bankmachine4_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine4_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine4_cmd_ready & ctrl_bankmachine4_auto_precharge)) begin
								bankmachine4_next_state <= 2'd2;
							end
						end else begin
							bankmachine4_next_state <= 1'd1;
						end
					end else begin
						bankmachine4_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_20 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine5_sink_valid = ctrl_bankmachine5_req_valid;
assign ctrl_bankmachine5_req_ready = ctrl_bankmachine5_sink_ready;
assign ctrl_bankmachine5_sink_payload_we = ctrl_bankmachine5_req_we;
assign ctrl_bankmachine5_sink_payload_addr = ctrl_bankmachine5_req_addr;
assign ctrl_bankmachine5_sink_sink_valid = ctrl_bankmachine5_source_valid;
assign ctrl_bankmachine5_source_ready = ctrl_bankmachine5_sink_sink_ready;
assign ctrl_bankmachine5_sink_sink_first = ctrl_bankmachine5_source_first;
assign ctrl_bankmachine5_sink_sink_last = ctrl_bankmachine5_source_last;
assign ctrl_bankmachine5_sink_sink_payload_we = ctrl_bankmachine5_source_payload_we;
assign ctrl_bankmachine5_sink_sink_payload_addr = ctrl_bankmachine5_source_payload_addr;
assign ctrl_bankmachine5_source_source_ready = (ctrl_bankmachine5_req_wdata_ready | ctrl_bankmachine5_req_rdata_valid);
assign ctrl_bankmachine5_req_lock = (ctrl_bankmachine5_source_valid | ctrl_bankmachine5_source_source_valid);
assign ctrl_bankmachine5_row_hit = (ctrl_bankmachine5_row == ctrl_bankmachine5_source_source_payload_addr[21:7]);
assign ctrl_bankmachine5_cmd_payload_ba = 3'd5;

// synthesis translate_off
reg dummy_d_21;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine5_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine5_row_col_n_addr_sel) begin
		ctrl_bankmachine5_cmd_payload_a <= ctrl_bankmachine5_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine5_cmd_payload_a <= ((ctrl_bankmachine5_auto_precharge <<< 4'd10) | {ctrl_bankmachine5_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_21 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine5_twtpcon_valid = ((ctrl_bankmachine5_cmd_valid & ctrl_bankmachine5_cmd_ready) & ctrl_bankmachine5_cmd_payload_is_write);
assign ctrl_bankmachine5_trccon_valid = ((ctrl_bankmachine5_cmd_valid & ctrl_bankmachine5_cmd_ready) & ctrl_bankmachine5_row_open);
assign ctrl_bankmachine5_trascon_valid = ((ctrl_bankmachine5_cmd_valid & ctrl_bankmachine5_cmd_ready) & ctrl_bankmachine5_row_open);
assign ctrl_bankmachine5_trtpcon_valid = ((ctrl_bankmachine5_cmd_valid & ctrl_bankmachine5_cmd_ready) & ctrl_bankmachine5_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_22;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine5_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine5_source_valid & ctrl_bankmachine5_source_source_valid)) begin
		if ((ctrl_bankmachine5_source_payload_addr[21:7] != ctrl_bankmachine5_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine5_auto_precharge <= (ctrl_bankmachine5_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_22 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine5_syncfifo5_din = {ctrl_bankmachine5_fifo_in_last, ctrl_bankmachine5_fifo_in_first, ctrl_bankmachine5_fifo_in_payload_addr, ctrl_bankmachine5_fifo_in_payload_we};
assign {ctrl_bankmachine5_fifo_out_last, ctrl_bankmachine5_fifo_out_first, ctrl_bankmachine5_fifo_out_payload_addr, ctrl_bankmachine5_fifo_out_payload_we} = ctrl_bankmachine5_syncfifo5_dout;
assign ctrl_bankmachine5_sink_ready = ctrl_bankmachine5_syncfifo5_writable;
assign ctrl_bankmachine5_syncfifo5_we = ctrl_bankmachine5_sink_valid;
assign ctrl_bankmachine5_fifo_in_first = ctrl_bankmachine5_sink_first;
assign ctrl_bankmachine5_fifo_in_last = ctrl_bankmachine5_sink_last;
assign ctrl_bankmachine5_fifo_in_payload_we = ctrl_bankmachine5_sink_payload_we;
assign ctrl_bankmachine5_fifo_in_payload_addr = ctrl_bankmachine5_sink_payload_addr;
assign ctrl_bankmachine5_source_valid = ctrl_bankmachine5_syncfifo5_readable;
assign ctrl_bankmachine5_source_first = ctrl_bankmachine5_fifo_out_first;
assign ctrl_bankmachine5_source_last = ctrl_bankmachine5_fifo_out_last;
assign ctrl_bankmachine5_source_payload_we = ctrl_bankmachine5_fifo_out_payload_we;
assign ctrl_bankmachine5_source_payload_addr = ctrl_bankmachine5_fifo_out_payload_addr;
assign ctrl_bankmachine5_syncfifo5_re = ctrl_bankmachine5_source_ready;

// synthesis translate_off
reg dummy_d_23;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine5_wrport_adr <= 3'd0;
	if (ctrl_bankmachine5_replace) begin
		ctrl_bankmachine5_wrport_adr <= (ctrl_bankmachine5_produce - 1'd1);
	end else begin
		ctrl_bankmachine5_wrport_adr <= ctrl_bankmachine5_produce;
	end
// synthesis translate_off
	dummy_d_23 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine5_wrport_dat_w = ctrl_bankmachine5_syncfifo5_din;
assign ctrl_bankmachine5_wrport_we = (ctrl_bankmachine5_syncfifo5_we & (ctrl_bankmachine5_syncfifo5_writable | ctrl_bankmachine5_replace));
assign ctrl_bankmachine5_do_read = (ctrl_bankmachine5_syncfifo5_readable & ctrl_bankmachine5_syncfifo5_re);
assign ctrl_bankmachine5_rdport_adr = ctrl_bankmachine5_consume;
assign ctrl_bankmachine5_syncfifo5_dout = ctrl_bankmachine5_rdport_dat_r;
assign ctrl_bankmachine5_syncfifo5_writable = (ctrl_bankmachine5_level != 4'd8);
assign ctrl_bankmachine5_syncfifo5_readable = (ctrl_bankmachine5_level != 1'd0);
assign ctrl_bankmachine5_pipe_valid_sink_ready = ((~ctrl_bankmachine5_pipe_valid_source_valid) | ctrl_bankmachine5_pipe_valid_source_ready);
assign ctrl_bankmachine5_pipe_valid_sink_valid = ctrl_bankmachine5_sink_sink_valid;
assign ctrl_bankmachine5_sink_sink_ready = ctrl_bankmachine5_pipe_valid_sink_ready;
assign ctrl_bankmachine5_pipe_valid_sink_first = ctrl_bankmachine5_sink_sink_first;
assign ctrl_bankmachine5_pipe_valid_sink_last = ctrl_bankmachine5_sink_sink_last;
assign ctrl_bankmachine5_pipe_valid_sink_payload_we = ctrl_bankmachine5_sink_sink_payload_we;
assign ctrl_bankmachine5_pipe_valid_sink_payload_addr = ctrl_bankmachine5_sink_sink_payload_addr;
assign ctrl_bankmachine5_source_source_valid = ctrl_bankmachine5_pipe_valid_source_valid;
assign ctrl_bankmachine5_pipe_valid_source_ready = ctrl_bankmachine5_source_source_ready;
assign ctrl_bankmachine5_source_source_first = ctrl_bankmachine5_pipe_valid_source_first;
assign ctrl_bankmachine5_source_source_last = ctrl_bankmachine5_pipe_valid_source_last;
assign ctrl_bankmachine5_source_source_payload_we = ctrl_bankmachine5_pipe_valid_source_payload_we;
assign ctrl_bankmachine5_source_source_payload_addr = ctrl_bankmachine5_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_24;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine5_req_wdata_ready <= 1'd0;
	ctrl_bankmachine5_req_rdata_valid <= 1'd0;
	ctrl_bankmachine5_refresh_gnt <= 1'd0;
	ctrl_bankmachine5_cmd_valid <= 1'd0;
	ctrl_bankmachine5_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine5_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine5_cmd_payload_we <= 1'd0;
	ctrl_bankmachine5_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine5_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine5_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine5_row_open <= 1'd0;
	ctrl_bankmachine5_row_close <= 1'd0;
	ctrl_bankmachine5_row_col_n_addr_sel <= 1'd0;
	bankmachine5_next_state <= 4'd0;
	bankmachine5_next_state <= bankmachine5_state;
	case (bankmachine5_state)
		1'd1: begin
			if (((ctrl_bankmachine5_twtpcon_ready & ctrl_bankmachine5_trtpcon_ready) & ctrl_bankmachine5_trascon_ready)) begin
				ctrl_bankmachine5_cmd_valid <= 1'd1;
				if (ctrl_bankmachine5_cmd_ready) begin
					bankmachine5_next_state <= 3'd5;
				end
				ctrl_bankmachine5_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine5_cmd_payload_we <= 1'd1;
				ctrl_bankmachine5_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine5_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine5_twtpcon_ready & ctrl_bankmachine5_trtpcon_ready) & ctrl_bankmachine5_trascon_ready)) begin
				bankmachine5_next_state <= 3'd5;
			end
			ctrl_bankmachine5_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine5_trccon_ready) begin
				ctrl_bankmachine5_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine5_row_open <= 1'd1;
				ctrl_bankmachine5_cmd_valid <= 1'd1;
				ctrl_bankmachine5_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine5_cmd_ready) begin
					bankmachine5_next_state <= 4'd8;
				end
				ctrl_bankmachine5_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine5_twtpcon_ready & ctrl_bankmachine5_trtpcon_ready) & ctrl_bankmachine5_trascon_ready)) begin
				ctrl_bankmachine5_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine5_row_close <= 1'd1;
			ctrl_bankmachine5_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine5_refresh_req)) begin
				bankmachine5_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine5_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine5_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine5_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine5_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine5_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine5_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine5_refresh_req) begin
				bankmachine5_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine5_source_source_valid) begin
					if (ctrl_bankmachine5_row_opened) begin
						if (ctrl_bankmachine5_row_hit) begin
							ctrl_bankmachine5_cmd_valid <= 1'd1;
							if (ctrl_bankmachine5_source_source_payload_we) begin
								ctrl_bankmachine5_req_wdata_ready <= ctrl_bankmachine5_cmd_ready;
								ctrl_bankmachine5_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine5_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine5_req_rdata_valid <= ctrl_bankmachine5_cmd_ready;
								ctrl_bankmachine5_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine5_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine5_cmd_ready & ctrl_bankmachine5_auto_precharge)) begin
								bankmachine5_next_state <= 2'd2;
							end
						end else begin
							bankmachine5_next_state <= 1'd1;
						end
					end else begin
						bankmachine5_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_24 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine6_sink_valid = ctrl_bankmachine6_req_valid;
assign ctrl_bankmachine6_req_ready = ctrl_bankmachine6_sink_ready;
assign ctrl_bankmachine6_sink_payload_we = ctrl_bankmachine6_req_we;
assign ctrl_bankmachine6_sink_payload_addr = ctrl_bankmachine6_req_addr;
assign ctrl_bankmachine6_sink_sink_valid = ctrl_bankmachine6_source_valid;
assign ctrl_bankmachine6_source_ready = ctrl_bankmachine6_sink_sink_ready;
assign ctrl_bankmachine6_sink_sink_first = ctrl_bankmachine6_source_first;
assign ctrl_bankmachine6_sink_sink_last = ctrl_bankmachine6_source_last;
assign ctrl_bankmachine6_sink_sink_payload_we = ctrl_bankmachine6_source_payload_we;
assign ctrl_bankmachine6_sink_sink_payload_addr = ctrl_bankmachine6_source_payload_addr;
assign ctrl_bankmachine6_source_source_ready = (ctrl_bankmachine6_req_wdata_ready | ctrl_bankmachine6_req_rdata_valid);
assign ctrl_bankmachine6_req_lock = (ctrl_bankmachine6_source_valid | ctrl_bankmachine6_source_source_valid);
assign ctrl_bankmachine6_row_hit = (ctrl_bankmachine6_row == ctrl_bankmachine6_source_source_payload_addr[21:7]);
assign ctrl_bankmachine6_cmd_payload_ba = 3'd6;

// synthesis translate_off
reg dummy_d_25;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine6_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine6_row_col_n_addr_sel) begin
		ctrl_bankmachine6_cmd_payload_a <= ctrl_bankmachine6_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine6_cmd_payload_a <= ((ctrl_bankmachine6_auto_precharge <<< 4'd10) | {ctrl_bankmachine6_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_25 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine6_twtpcon_valid = ((ctrl_bankmachine6_cmd_valid & ctrl_bankmachine6_cmd_ready) & ctrl_bankmachine6_cmd_payload_is_write);
assign ctrl_bankmachine6_trccon_valid = ((ctrl_bankmachine6_cmd_valid & ctrl_bankmachine6_cmd_ready) & ctrl_bankmachine6_row_open);
assign ctrl_bankmachine6_trascon_valid = ((ctrl_bankmachine6_cmd_valid & ctrl_bankmachine6_cmd_ready) & ctrl_bankmachine6_row_open);
assign ctrl_bankmachine6_trtpcon_valid = ((ctrl_bankmachine6_cmd_valid & ctrl_bankmachine6_cmd_ready) & ctrl_bankmachine6_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_26;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine6_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine6_source_valid & ctrl_bankmachine6_source_source_valid)) begin
		if ((ctrl_bankmachine6_source_payload_addr[21:7] != ctrl_bankmachine6_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine6_auto_precharge <= (ctrl_bankmachine6_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_26 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine6_syncfifo6_din = {ctrl_bankmachine6_fifo_in_last, ctrl_bankmachine6_fifo_in_first, ctrl_bankmachine6_fifo_in_payload_addr, ctrl_bankmachine6_fifo_in_payload_we};
assign {ctrl_bankmachine6_fifo_out_last, ctrl_bankmachine6_fifo_out_first, ctrl_bankmachine6_fifo_out_payload_addr, ctrl_bankmachine6_fifo_out_payload_we} = ctrl_bankmachine6_syncfifo6_dout;
assign ctrl_bankmachine6_sink_ready = ctrl_bankmachine6_syncfifo6_writable;
assign ctrl_bankmachine6_syncfifo6_we = ctrl_bankmachine6_sink_valid;
assign ctrl_bankmachine6_fifo_in_first = ctrl_bankmachine6_sink_first;
assign ctrl_bankmachine6_fifo_in_last = ctrl_bankmachine6_sink_last;
assign ctrl_bankmachine6_fifo_in_payload_we = ctrl_bankmachine6_sink_payload_we;
assign ctrl_bankmachine6_fifo_in_payload_addr = ctrl_bankmachine6_sink_payload_addr;
assign ctrl_bankmachine6_source_valid = ctrl_bankmachine6_syncfifo6_readable;
assign ctrl_bankmachine6_source_first = ctrl_bankmachine6_fifo_out_first;
assign ctrl_bankmachine6_source_last = ctrl_bankmachine6_fifo_out_last;
assign ctrl_bankmachine6_source_payload_we = ctrl_bankmachine6_fifo_out_payload_we;
assign ctrl_bankmachine6_source_payload_addr = ctrl_bankmachine6_fifo_out_payload_addr;
assign ctrl_bankmachine6_syncfifo6_re = ctrl_bankmachine6_source_ready;

// synthesis translate_off
reg dummy_d_27;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine6_wrport_adr <= 3'd0;
	if (ctrl_bankmachine6_replace) begin
		ctrl_bankmachine6_wrport_adr <= (ctrl_bankmachine6_produce - 1'd1);
	end else begin
		ctrl_bankmachine6_wrport_adr <= ctrl_bankmachine6_produce;
	end
// synthesis translate_off
	dummy_d_27 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine6_wrport_dat_w = ctrl_bankmachine6_syncfifo6_din;
assign ctrl_bankmachine6_wrport_we = (ctrl_bankmachine6_syncfifo6_we & (ctrl_bankmachine6_syncfifo6_writable | ctrl_bankmachine6_replace));
assign ctrl_bankmachine6_do_read = (ctrl_bankmachine6_syncfifo6_readable & ctrl_bankmachine6_syncfifo6_re);
assign ctrl_bankmachine6_rdport_adr = ctrl_bankmachine6_consume;
assign ctrl_bankmachine6_syncfifo6_dout = ctrl_bankmachine6_rdport_dat_r;
assign ctrl_bankmachine6_syncfifo6_writable = (ctrl_bankmachine6_level != 4'd8);
assign ctrl_bankmachine6_syncfifo6_readable = (ctrl_bankmachine6_level != 1'd0);
assign ctrl_bankmachine6_pipe_valid_sink_ready = ((~ctrl_bankmachine6_pipe_valid_source_valid) | ctrl_bankmachine6_pipe_valid_source_ready);
assign ctrl_bankmachine6_pipe_valid_sink_valid = ctrl_bankmachine6_sink_sink_valid;
assign ctrl_bankmachine6_sink_sink_ready = ctrl_bankmachine6_pipe_valid_sink_ready;
assign ctrl_bankmachine6_pipe_valid_sink_first = ctrl_bankmachine6_sink_sink_first;
assign ctrl_bankmachine6_pipe_valid_sink_last = ctrl_bankmachine6_sink_sink_last;
assign ctrl_bankmachine6_pipe_valid_sink_payload_we = ctrl_bankmachine6_sink_sink_payload_we;
assign ctrl_bankmachine6_pipe_valid_sink_payload_addr = ctrl_bankmachine6_sink_sink_payload_addr;
assign ctrl_bankmachine6_source_source_valid = ctrl_bankmachine6_pipe_valid_source_valid;
assign ctrl_bankmachine6_pipe_valid_source_ready = ctrl_bankmachine6_source_source_ready;
assign ctrl_bankmachine6_source_source_first = ctrl_bankmachine6_pipe_valid_source_first;
assign ctrl_bankmachine6_source_source_last = ctrl_bankmachine6_pipe_valid_source_last;
assign ctrl_bankmachine6_source_source_payload_we = ctrl_bankmachine6_pipe_valid_source_payload_we;
assign ctrl_bankmachine6_source_source_payload_addr = ctrl_bankmachine6_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_28;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine6_req_wdata_ready <= 1'd0;
	ctrl_bankmachine6_req_rdata_valid <= 1'd0;
	ctrl_bankmachine6_refresh_gnt <= 1'd0;
	ctrl_bankmachine6_cmd_valid <= 1'd0;
	ctrl_bankmachine6_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine6_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine6_cmd_payload_we <= 1'd0;
	ctrl_bankmachine6_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine6_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine6_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine6_row_open <= 1'd0;
	ctrl_bankmachine6_row_close <= 1'd0;
	ctrl_bankmachine6_row_col_n_addr_sel <= 1'd0;
	bankmachine6_next_state <= 4'd0;
	bankmachine6_next_state <= bankmachine6_state;
	case (bankmachine6_state)
		1'd1: begin
			if (((ctrl_bankmachine6_twtpcon_ready & ctrl_bankmachine6_trtpcon_ready) & ctrl_bankmachine6_trascon_ready)) begin
				ctrl_bankmachine6_cmd_valid <= 1'd1;
				if (ctrl_bankmachine6_cmd_ready) begin
					bankmachine6_next_state <= 3'd5;
				end
				ctrl_bankmachine6_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine6_cmd_payload_we <= 1'd1;
				ctrl_bankmachine6_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine6_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine6_twtpcon_ready & ctrl_bankmachine6_trtpcon_ready) & ctrl_bankmachine6_trascon_ready)) begin
				bankmachine6_next_state <= 3'd5;
			end
			ctrl_bankmachine6_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine6_trccon_ready) begin
				ctrl_bankmachine6_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine6_row_open <= 1'd1;
				ctrl_bankmachine6_cmd_valid <= 1'd1;
				ctrl_bankmachine6_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine6_cmd_ready) begin
					bankmachine6_next_state <= 4'd8;
				end
				ctrl_bankmachine6_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine6_twtpcon_ready & ctrl_bankmachine6_trtpcon_ready) & ctrl_bankmachine6_trascon_ready)) begin
				ctrl_bankmachine6_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine6_row_close <= 1'd1;
			ctrl_bankmachine6_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine6_refresh_req)) begin
				bankmachine6_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine6_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine6_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine6_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine6_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine6_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine6_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine6_refresh_req) begin
				bankmachine6_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine6_source_source_valid) begin
					if (ctrl_bankmachine6_row_opened) begin
						if (ctrl_bankmachine6_row_hit) begin
							ctrl_bankmachine6_cmd_valid <= 1'd1;
							if (ctrl_bankmachine6_source_source_payload_we) begin
								ctrl_bankmachine6_req_wdata_ready <= ctrl_bankmachine6_cmd_ready;
								ctrl_bankmachine6_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine6_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine6_req_rdata_valid <= ctrl_bankmachine6_cmd_ready;
								ctrl_bankmachine6_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine6_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine6_cmd_ready & ctrl_bankmachine6_auto_precharge)) begin
								bankmachine6_next_state <= 2'd2;
							end
						end else begin
							bankmachine6_next_state <= 1'd1;
						end
					end else begin
						bankmachine6_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_28 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine7_sink_valid = ctrl_bankmachine7_req_valid;
assign ctrl_bankmachine7_req_ready = ctrl_bankmachine7_sink_ready;
assign ctrl_bankmachine7_sink_payload_we = ctrl_bankmachine7_req_we;
assign ctrl_bankmachine7_sink_payload_addr = ctrl_bankmachine7_req_addr;
assign ctrl_bankmachine7_sink_sink_valid = ctrl_bankmachine7_source_valid;
assign ctrl_bankmachine7_source_ready = ctrl_bankmachine7_sink_sink_ready;
assign ctrl_bankmachine7_sink_sink_first = ctrl_bankmachine7_source_first;
assign ctrl_bankmachine7_sink_sink_last = ctrl_bankmachine7_source_last;
assign ctrl_bankmachine7_sink_sink_payload_we = ctrl_bankmachine7_source_payload_we;
assign ctrl_bankmachine7_sink_sink_payload_addr = ctrl_bankmachine7_source_payload_addr;
assign ctrl_bankmachine7_source_source_ready = (ctrl_bankmachine7_req_wdata_ready | ctrl_bankmachine7_req_rdata_valid);
assign ctrl_bankmachine7_req_lock = (ctrl_bankmachine7_source_valid | ctrl_bankmachine7_source_source_valid);
assign ctrl_bankmachine7_row_hit = (ctrl_bankmachine7_row == ctrl_bankmachine7_source_source_payload_addr[21:7]);
assign ctrl_bankmachine7_cmd_payload_ba = 3'd7;

// synthesis translate_off
reg dummy_d_29;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine7_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine7_row_col_n_addr_sel) begin
		ctrl_bankmachine7_cmd_payload_a <= ctrl_bankmachine7_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine7_cmd_payload_a <= ((ctrl_bankmachine7_auto_precharge <<< 4'd10) | {ctrl_bankmachine7_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_29 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine7_twtpcon_valid = ((ctrl_bankmachine7_cmd_valid & ctrl_bankmachine7_cmd_ready) & ctrl_bankmachine7_cmd_payload_is_write);
assign ctrl_bankmachine7_trccon_valid = ((ctrl_bankmachine7_cmd_valid & ctrl_bankmachine7_cmd_ready) & ctrl_bankmachine7_row_open);
assign ctrl_bankmachine7_trascon_valid = ((ctrl_bankmachine7_cmd_valid & ctrl_bankmachine7_cmd_ready) & ctrl_bankmachine7_row_open);
assign ctrl_bankmachine7_trtpcon_valid = ((ctrl_bankmachine7_cmd_valid & ctrl_bankmachine7_cmd_ready) & ctrl_bankmachine7_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_30;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine7_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine7_source_valid & ctrl_bankmachine7_source_source_valid)) begin
		if ((ctrl_bankmachine7_source_payload_addr[21:7] != ctrl_bankmachine7_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine7_auto_precharge <= (ctrl_bankmachine7_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_30 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine7_syncfifo7_din = {ctrl_bankmachine7_fifo_in_last, ctrl_bankmachine7_fifo_in_first, ctrl_bankmachine7_fifo_in_payload_addr, ctrl_bankmachine7_fifo_in_payload_we};
assign {ctrl_bankmachine7_fifo_out_last, ctrl_bankmachine7_fifo_out_first, ctrl_bankmachine7_fifo_out_payload_addr, ctrl_bankmachine7_fifo_out_payload_we} = ctrl_bankmachine7_syncfifo7_dout;
assign ctrl_bankmachine7_sink_ready = ctrl_bankmachine7_syncfifo7_writable;
assign ctrl_bankmachine7_syncfifo7_we = ctrl_bankmachine7_sink_valid;
assign ctrl_bankmachine7_fifo_in_first = ctrl_bankmachine7_sink_first;
assign ctrl_bankmachine7_fifo_in_last = ctrl_bankmachine7_sink_last;
assign ctrl_bankmachine7_fifo_in_payload_we = ctrl_bankmachine7_sink_payload_we;
assign ctrl_bankmachine7_fifo_in_payload_addr = ctrl_bankmachine7_sink_payload_addr;
assign ctrl_bankmachine7_source_valid = ctrl_bankmachine7_syncfifo7_readable;
assign ctrl_bankmachine7_source_first = ctrl_bankmachine7_fifo_out_first;
assign ctrl_bankmachine7_source_last = ctrl_bankmachine7_fifo_out_last;
assign ctrl_bankmachine7_source_payload_we = ctrl_bankmachine7_fifo_out_payload_we;
assign ctrl_bankmachine7_source_payload_addr = ctrl_bankmachine7_fifo_out_payload_addr;
assign ctrl_bankmachine7_syncfifo7_re = ctrl_bankmachine7_source_ready;

// synthesis translate_off
reg dummy_d_31;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine7_wrport_adr <= 3'd0;
	if (ctrl_bankmachine7_replace) begin
		ctrl_bankmachine7_wrport_adr <= (ctrl_bankmachine7_produce - 1'd1);
	end else begin
		ctrl_bankmachine7_wrport_adr <= ctrl_bankmachine7_produce;
	end
// synthesis translate_off
	dummy_d_31 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine7_wrport_dat_w = ctrl_bankmachine7_syncfifo7_din;
assign ctrl_bankmachine7_wrport_we = (ctrl_bankmachine7_syncfifo7_we & (ctrl_bankmachine7_syncfifo7_writable | ctrl_bankmachine7_replace));
assign ctrl_bankmachine7_do_read = (ctrl_bankmachine7_syncfifo7_readable & ctrl_bankmachine7_syncfifo7_re);
assign ctrl_bankmachine7_rdport_adr = ctrl_bankmachine7_consume;
assign ctrl_bankmachine7_syncfifo7_dout = ctrl_bankmachine7_rdport_dat_r;
assign ctrl_bankmachine7_syncfifo7_writable = (ctrl_bankmachine7_level != 4'd8);
assign ctrl_bankmachine7_syncfifo7_readable = (ctrl_bankmachine7_level != 1'd0);
assign ctrl_bankmachine7_pipe_valid_sink_ready = ((~ctrl_bankmachine7_pipe_valid_source_valid) | ctrl_bankmachine7_pipe_valid_source_ready);
assign ctrl_bankmachine7_pipe_valid_sink_valid = ctrl_bankmachine7_sink_sink_valid;
assign ctrl_bankmachine7_sink_sink_ready = ctrl_bankmachine7_pipe_valid_sink_ready;
assign ctrl_bankmachine7_pipe_valid_sink_first = ctrl_bankmachine7_sink_sink_first;
assign ctrl_bankmachine7_pipe_valid_sink_last = ctrl_bankmachine7_sink_sink_last;
assign ctrl_bankmachine7_pipe_valid_sink_payload_we = ctrl_bankmachine7_sink_sink_payload_we;
assign ctrl_bankmachine7_pipe_valid_sink_payload_addr = ctrl_bankmachine7_sink_sink_payload_addr;
assign ctrl_bankmachine7_source_source_valid = ctrl_bankmachine7_pipe_valid_source_valid;
assign ctrl_bankmachine7_pipe_valid_source_ready = ctrl_bankmachine7_source_source_ready;
assign ctrl_bankmachine7_source_source_first = ctrl_bankmachine7_pipe_valid_source_first;
assign ctrl_bankmachine7_source_source_last = ctrl_bankmachine7_pipe_valid_source_last;
assign ctrl_bankmachine7_source_source_payload_we = ctrl_bankmachine7_pipe_valid_source_payload_we;
assign ctrl_bankmachine7_source_source_payload_addr = ctrl_bankmachine7_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_32;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine7_req_wdata_ready <= 1'd0;
	ctrl_bankmachine7_req_rdata_valid <= 1'd0;
	ctrl_bankmachine7_refresh_gnt <= 1'd0;
	ctrl_bankmachine7_cmd_valid <= 1'd0;
	ctrl_bankmachine7_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine7_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine7_cmd_payload_we <= 1'd0;
	ctrl_bankmachine7_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine7_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine7_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine7_row_open <= 1'd0;
	ctrl_bankmachine7_row_close <= 1'd0;
	ctrl_bankmachine7_row_col_n_addr_sel <= 1'd0;
	bankmachine7_next_state <= 4'd0;
	bankmachine7_next_state <= bankmachine7_state;
	case (bankmachine7_state)
		1'd1: begin
			if (((ctrl_bankmachine7_twtpcon_ready & ctrl_bankmachine7_trtpcon_ready) & ctrl_bankmachine7_trascon_ready)) begin
				ctrl_bankmachine7_cmd_valid <= 1'd1;
				if (ctrl_bankmachine7_cmd_ready) begin
					bankmachine7_next_state <= 3'd5;
				end
				ctrl_bankmachine7_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine7_cmd_payload_we <= 1'd1;
				ctrl_bankmachine7_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine7_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine7_twtpcon_ready & ctrl_bankmachine7_trtpcon_ready) & ctrl_bankmachine7_trascon_ready)) begin
				bankmachine7_next_state <= 3'd5;
			end
			ctrl_bankmachine7_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine7_trccon_ready) begin
				ctrl_bankmachine7_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine7_row_open <= 1'd1;
				ctrl_bankmachine7_cmd_valid <= 1'd1;
				ctrl_bankmachine7_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine7_cmd_ready) begin
					bankmachine7_next_state <= 4'd8;
				end
				ctrl_bankmachine7_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine7_twtpcon_ready & ctrl_bankmachine7_trtpcon_ready) & ctrl_bankmachine7_trascon_ready)) begin
				ctrl_bankmachine7_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine7_row_close <= 1'd1;
			ctrl_bankmachine7_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine7_refresh_req)) begin
				bankmachine7_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine7_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine7_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine7_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine7_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine7_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine7_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine7_refresh_req) begin
				bankmachine7_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine7_source_source_valid) begin
					if (ctrl_bankmachine7_row_opened) begin
						if (ctrl_bankmachine7_row_hit) begin
							ctrl_bankmachine7_cmd_valid <= 1'd1;
							if (ctrl_bankmachine7_source_source_payload_we) begin
								ctrl_bankmachine7_req_wdata_ready <= ctrl_bankmachine7_cmd_ready;
								ctrl_bankmachine7_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine7_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine7_req_rdata_valid <= ctrl_bankmachine7_cmd_ready;
								ctrl_bankmachine7_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine7_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine7_cmd_ready & ctrl_bankmachine7_auto_precharge)) begin
								bankmachine7_next_state <= 2'd2;
							end
						end else begin
							bankmachine7_next_state <= 1'd1;
						end
					end else begin
						bankmachine7_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_32 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine8_sink_valid = ctrl_bankmachine8_req_valid;
assign ctrl_bankmachine8_req_ready = ctrl_bankmachine8_sink_ready;
assign ctrl_bankmachine8_sink_payload_we = ctrl_bankmachine8_req_we;
assign ctrl_bankmachine8_sink_payload_addr = ctrl_bankmachine8_req_addr;
assign ctrl_bankmachine8_sink_sink_valid = ctrl_bankmachine8_source_valid;
assign ctrl_bankmachine8_source_ready = ctrl_bankmachine8_sink_sink_ready;
assign ctrl_bankmachine8_sink_sink_first = ctrl_bankmachine8_source_first;
assign ctrl_bankmachine8_sink_sink_last = ctrl_bankmachine8_source_last;
assign ctrl_bankmachine8_sink_sink_payload_we = ctrl_bankmachine8_source_payload_we;
assign ctrl_bankmachine8_sink_sink_payload_addr = ctrl_bankmachine8_source_payload_addr;
assign ctrl_bankmachine8_source_source_ready = (ctrl_bankmachine8_req_wdata_ready | ctrl_bankmachine8_req_rdata_valid);
assign ctrl_bankmachine8_req_lock = (ctrl_bankmachine8_source_valid | ctrl_bankmachine8_source_source_valid);
assign ctrl_bankmachine8_row_hit = (ctrl_bankmachine8_row == ctrl_bankmachine8_source_source_payload_addr[21:7]);
assign ctrl_bankmachine8_cmd_payload_ba = 4'd8;

// synthesis translate_off
reg dummy_d_33;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine8_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine8_row_col_n_addr_sel) begin
		ctrl_bankmachine8_cmd_payload_a <= ctrl_bankmachine8_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine8_cmd_payload_a <= ((ctrl_bankmachine8_auto_precharge <<< 4'd10) | {ctrl_bankmachine8_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_33 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine8_twtpcon_valid = ((ctrl_bankmachine8_cmd_valid & ctrl_bankmachine8_cmd_ready) & ctrl_bankmachine8_cmd_payload_is_write);
assign ctrl_bankmachine8_trccon_valid = ((ctrl_bankmachine8_cmd_valid & ctrl_bankmachine8_cmd_ready) & ctrl_bankmachine8_row_open);
assign ctrl_bankmachine8_trascon_valid = ((ctrl_bankmachine8_cmd_valid & ctrl_bankmachine8_cmd_ready) & ctrl_bankmachine8_row_open);
assign ctrl_bankmachine8_trtpcon_valid = ((ctrl_bankmachine8_cmd_valid & ctrl_bankmachine8_cmd_ready) & ctrl_bankmachine8_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_34;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine8_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine8_source_valid & ctrl_bankmachine8_source_source_valid)) begin
		if ((ctrl_bankmachine8_source_payload_addr[21:7] != ctrl_bankmachine8_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine8_auto_precharge <= (ctrl_bankmachine8_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_34 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine8_syncfifo8_din = {ctrl_bankmachine8_fifo_in_last, ctrl_bankmachine8_fifo_in_first, ctrl_bankmachine8_fifo_in_payload_addr, ctrl_bankmachine8_fifo_in_payload_we};
assign {ctrl_bankmachine8_fifo_out_last, ctrl_bankmachine8_fifo_out_first, ctrl_bankmachine8_fifo_out_payload_addr, ctrl_bankmachine8_fifo_out_payload_we} = ctrl_bankmachine8_syncfifo8_dout;
assign ctrl_bankmachine8_sink_ready = ctrl_bankmachine8_syncfifo8_writable;
assign ctrl_bankmachine8_syncfifo8_we = ctrl_bankmachine8_sink_valid;
assign ctrl_bankmachine8_fifo_in_first = ctrl_bankmachine8_sink_first;
assign ctrl_bankmachine8_fifo_in_last = ctrl_bankmachine8_sink_last;
assign ctrl_bankmachine8_fifo_in_payload_we = ctrl_bankmachine8_sink_payload_we;
assign ctrl_bankmachine8_fifo_in_payload_addr = ctrl_bankmachine8_sink_payload_addr;
assign ctrl_bankmachine8_source_valid = ctrl_bankmachine8_syncfifo8_readable;
assign ctrl_bankmachine8_source_first = ctrl_bankmachine8_fifo_out_first;
assign ctrl_bankmachine8_source_last = ctrl_bankmachine8_fifo_out_last;
assign ctrl_bankmachine8_source_payload_we = ctrl_bankmachine8_fifo_out_payload_we;
assign ctrl_bankmachine8_source_payload_addr = ctrl_bankmachine8_fifo_out_payload_addr;
assign ctrl_bankmachine8_syncfifo8_re = ctrl_bankmachine8_source_ready;

// synthesis translate_off
reg dummy_d_35;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine8_wrport_adr <= 3'd0;
	if (ctrl_bankmachine8_replace) begin
		ctrl_bankmachine8_wrport_adr <= (ctrl_bankmachine8_produce - 1'd1);
	end else begin
		ctrl_bankmachine8_wrport_adr <= ctrl_bankmachine8_produce;
	end
// synthesis translate_off
	dummy_d_35 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine8_wrport_dat_w = ctrl_bankmachine8_syncfifo8_din;
assign ctrl_bankmachine8_wrport_we = (ctrl_bankmachine8_syncfifo8_we & (ctrl_bankmachine8_syncfifo8_writable | ctrl_bankmachine8_replace));
assign ctrl_bankmachine8_do_read = (ctrl_bankmachine8_syncfifo8_readable & ctrl_bankmachine8_syncfifo8_re);
assign ctrl_bankmachine8_rdport_adr = ctrl_bankmachine8_consume;
assign ctrl_bankmachine8_syncfifo8_dout = ctrl_bankmachine8_rdport_dat_r;
assign ctrl_bankmachine8_syncfifo8_writable = (ctrl_bankmachine8_level != 4'd8);
assign ctrl_bankmachine8_syncfifo8_readable = (ctrl_bankmachine8_level != 1'd0);
assign ctrl_bankmachine8_pipe_valid_sink_ready = ((~ctrl_bankmachine8_pipe_valid_source_valid) | ctrl_bankmachine8_pipe_valid_source_ready);
assign ctrl_bankmachine8_pipe_valid_sink_valid = ctrl_bankmachine8_sink_sink_valid;
assign ctrl_bankmachine8_sink_sink_ready = ctrl_bankmachine8_pipe_valid_sink_ready;
assign ctrl_bankmachine8_pipe_valid_sink_first = ctrl_bankmachine8_sink_sink_first;
assign ctrl_bankmachine8_pipe_valid_sink_last = ctrl_bankmachine8_sink_sink_last;
assign ctrl_bankmachine8_pipe_valid_sink_payload_we = ctrl_bankmachine8_sink_sink_payload_we;
assign ctrl_bankmachine8_pipe_valid_sink_payload_addr = ctrl_bankmachine8_sink_sink_payload_addr;
assign ctrl_bankmachine8_source_source_valid = ctrl_bankmachine8_pipe_valid_source_valid;
assign ctrl_bankmachine8_pipe_valid_source_ready = ctrl_bankmachine8_source_source_ready;
assign ctrl_bankmachine8_source_source_first = ctrl_bankmachine8_pipe_valid_source_first;
assign ctrl_bankmachine8_source_source_last = ctrl_bankmachine8_pipe_valid_source_last;
assign ctrl_bankmachine8_source_source_payload_we = ctrl_bankmachine8_pipe_valid_source_payload_we;
assign ctrl_bankmachine8_source_source_payload_addr = ctrl_bankmachine8_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_36;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine8_req_wdata_ready <= 1'd0;
	ctrl_bankmachine8_req_rdata_valid <= 1'd0;
	ctrl_bankmachine8_refresh_gnt <= 1'd0;
	ctrl_bankmachine8_cmd_valid <= 1'd0;
	ctrl_bankmachine8_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine8_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine8_cmd_payload_we <= 1'd0;
	ctrl_bankmachine8_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine8_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine8_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine8_row_open <= 1'd0;
	ctrl_bankmachine8_row_close <= 1'd0;
	ctrl_bankmachine8_row_col_n_addr_sel <= 1'd0;
	bankmachine8_next_state <= 4'd0;
	bankmachine8_next_state <= bankmachine8_state;
	case (bankmachine8_state)
		1'd1: begin
			if (((ctrl_bankmachine8_twtpcon_ready & ctrl_bankmachine8_trtpcon_ready) & ctrl_bankmachine8_trascon_ready)) begin
				ctrl_bankmachine8_cmd_valid <= 1'd1;
				if (ctrl_bankmachine8_cmd_ready) begin
					bankmachine8_next_state <= 3'd5;
				end
				ctrl_bankmachine8_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine8_cmd_payload_we <= 1'd1;
				ctrl_bankmachine8_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine8_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine8_twtpcon_ready & ctrl_bankmachine8_trtpcon_ready) & ctrl_bankmachine8_trascon_ready)) begin
				bankmachine8_next_state <= 3'd5;
			end
			ctrl_bankmachine8_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine8_trccon_ready) begin
				ctrl_bankmachine8_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine8_row_open <= 1'd1;
				ctrl_bankmachine8_cmd_valid <= 1'd1;
				ctrl_bankmachine8_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine8_cmd_ready) begin
					bankmachine8_next_state <= 4'd8;
				end
				ctrl_bankmachine8_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine8_twtpcon_ready & ctrl_bankmachine8_trtpcon_ready) & ctrl_bankmachine8_trascon_ready)) begin
				ctrl_bankmachine8_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine8_row_close <= 1'd1;
			ctrl_bankmachine8_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine8_refresh_req)) begin
				bankmachine8_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine8_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine8_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine8_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine8_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine8_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine8_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine8_refresh_req) begin
				bankmachine8_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine8_source_source_valid) begin
					if (ctrl_bankmachine8_row_opened) begin
						if (ctrl_bankmachine8_row_hit) begin
							ctrl_bankmachine8_cmd_valid <= 1'd1;
							if (ctrl_bankmachine8_source_source_payload_we) begin
								ctrl_bankmachine8_req_wdata_ready <= ctrl_bankmachine8_cmd_ready;
								ctrl_bankmachine8_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine8_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine8_req_rdata_valid <= ctrl_bankmachine8_cmd_ready;
								ctrl_bankmachine8_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine8_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine8_cmd_ready & ctrl_bankmachine8_auto_precharge)) begin
								bankmachine8_next_state <= 2'd2;
							end
						end else begin
							bankmachine8_next_state <= 1'd1;
						end
					end else begin
						bankmachine8_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_36 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine9_sink_valid = ctrl_bankmachine9_req_valid;
assign ctrl_bankmachine9_req_ready = ctrl_bankmachine9_sink_ready;
assign ctrl_bankmachine9_sink_payload_we = ctrl_bankmachine9_req_we;
assign ctrl_bankmachine9_sink_payload_addr = ctrl_bankmachine9_req_addr;
assign ctrl_bankmachine9_sink_sink_valid = ctrl_bankmachine9_source_valid;
assign ctrl_bankmachine9_source_ready = ctrl_bankmachine9_sink_sink_ready;
assign ctrl_bankmachine9_sink_sink_first = ctrl_bankmachine9_source_first;
assign ctrl_bankmachine9_sink_sink_last = ctrl_bankmachine9_source_last;
assign ctrl_bankmachine9_sink_sink_payload_we = ctrl_bankmachine9_source_payload_we;
assign ctrl_bankmachine9_sink_sink_payload_addr = ctrl_bankmachine9_source_payload_addr;
assign ctrl_bankmachine9_source_source_ready = (ctrl_bankmachine9_req_wdata_ready | ctrl_bankmachine9_req_rdata_valid);
assign ctrl_bankmachine9_req_lock = (ctrl_bankmachine9_source_valid | ctrl_bankmachine9_source_source_valid);
assign ctrl_bankmachine9_row_hit = (ctrl_bankmachine9_row == ctrl_bankmachine9_source_source_payload_addr[21:7]);
assign ctrl_bankmachine9_cmd_payload_ba = 4'd9;

// synthesis translate_off
reg dummy_d_37;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine9_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine9_row_col_n_addr_sel) begin
		ctrl_bankmachine9_cmd_payload_a <= ctrl_bankmachine9_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine9_cmd_payload_a <= ((ctrl_bankmachine9_auto_precharge <<< 4'd10) | {ctrl_bankmachine9_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_37 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine9_twtpcon_valid = ((ctrl_bankmachine9_cmd_valid & ctrl_bankmachine9_cmd_ready) & ctrl_bankmachine9_cmd_payload_is_write);
assign ctrl_bankmachine9_trccon_valid = ((ctrl_bankmachine9_cmd_valid & ctrl_bankmachine9_cmd_ready) & ctrl_bankmachine9_row_open);
assign ctrl_bankmachine9_trascon_valid = ((ctrl_bankmachine9_cmd_valid & ctrl_bankmachine9_cmd_ready) & ctrl_bankmachine9_row_open);
assign ctrl_bankmachine9_trtpcon_valid = ((ctrl_bankmachine9_cmd_valid & ctrl_bankmachine9_cmd_ready) & ctrl_bankmachine9_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_38;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine9_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine9_source_valid & ctrl_bankmachine9_source_source_valid)) begin
		if ((ctrl_bankmachine9_source_payload_addr[21:7] != ctrl_bankmachine9_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine9_auto_precharge <= (ctrl_bankmachine9_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_38 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine9_syncfifo9_din = {ctrl_bankmachine9_fifo_in_last, ctrl_bankmachine9_fifo_in_first, ctrl_bankmachine9_fifo_in_payload_addr, ctrl_bankmachine9_fifo_in_payload_we};
assign {ctrl_bankmachine9_fifo_out_last, ctrl_bankmachine9_fifo_out_first, ctrl_bankmachine9_fifo_out_payload_addr, ctrl_bankmachine9_fifo_out_payload_we} = ctrl_bankmachine9_syncfifo9_dout;
assign ctrl_bankmachine9_sink_ready = ctrl_bankmachine9_syncfifo9_writable;
assign ctrl_bankmachine9_syncfifo9_we = ctrl_bankmachine9_sink_valid;
assign ctrl_bankmachine9_fifo_in_first = ctrl_bankmachine9_sink_first;
assign ctrl_bankmachine9_fifo_in_last = ctrl_bankmachine9_sink_last;
assign ctrl_bankmachine9_fifo_in_payload_we = ctrl_bankmachine9_sink_payload_we;
assign ctrl_bankmachine9_fifo_in_payload_addr = ctrl_bankmachine9_sink_payload_addr;
assign ctrl_bankmachine9_source_valid = ctrl_bankmachine9_syncfifo9_readable;
assign ctrl_bankmachine9_source_first = ctrl_bankmachine9_fifo_out_first;
assign ctrl_bankmachine9_source_last = ctrl_bankmachine9_fifo_out_last;
assign ctrl_bankmachine9_source_payload_we = ctrl_bankmachine9_fifo_out_payload_we;
assign ctrl_bankmachine9_source_payload_addr = ctrl_bankmachine9_fifo_out_payload_addr;
assign ctrl_bankmachine9_syncfifo9_re = ctrl_bankmachine9_source_ready;

// synthesis translate_off
reg dummy_d_39;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine9_wrport_adr <= 3'd0;
	if (ctrl_bankmachine9_replace) begin
		ctrl_bankmachine9_wrport_adr <= (ctrl_bankmachine9_produce - 1'd1);
	end else begin
		ctrl_bankmachine9_wrport_adr <= ctrl_bankmachine9_produce;
	end
// synthesis translate_off
	dummy_d_39 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine9_wrport_dat_w = ctrl_bankmachine9_syncfifo9_din;
assign ctrl_bankmachine9_wrport_we = (ctrl_bankmachine9_syncfifo9_we & (ctrl_bankmachine9_syncfifo9_writable | ctrl_bankmachine9_replace));
assign ctrl_bankmachine9_do_read = (ctrl_bankmachine9_syncfifo9_readable & ctrl_bankmachine9_syncfifo9_re);
assign ctrl_bankmachine9_rdport_adr = ctrl_bankmachine9_consume;
assign ctrl_bankmachine9_syncfifo9_dout = ctrl_bankmachine9_rdport_dat_r;
assign ctrl_bankmachine9_syncfifo9_writable = (ctrl_bankmachine9_level != 4'd8);
assign ctrl_bankmachine9_syncfifo9_readable = (ctrl_bankmachine9_level != 1'd0);
assign ctrl_bankmachine9_pipe_valid_sink_ready = ((~ctrl_bankmachine9_pipe_valid_source_valid) | ctrl_bankmachine9_pipe_valid_source_ready);
assign ctrl_bankmachine9_pipe_valid_sink_valid = ctrl_bankmachine9_sink_sink_valid;
assign ctrl_bankmachine9_sink_sink_ready = ctrl_bankmachine9_pipe_valid_sink_ready;
assign ctrl_bankmachine9_pipe_valid_sink_first = ctrl_bankmachine9_sink_sink_first;
assign ctrl_bankmachine9_pipe_valid_sink_last = ctrl_bankmachine9_sink_sink_last;
assign ctrl_bankmachine9_pipe_valid_sink_payload_we = ctrl_bankmachine9_sink_sink_payload_we;
assign ctrl_bankmachine9_pipe_valid_sink_payload_addr = ctrl_bankmachine9_sink_sink_payload_addr;
assign ctrl_bankmachine9_source_source_valid = ctrl_bankmachine9_pipe_valid_source_valid;
assign ctrl_bankmachine9_pipe_valid_source_ready = ctrl_bankmachine9_source_source_ready;
assign ctrl_bankmachine9_source_source_first = ctrl_bankmachine9_pipe_valid_source_first;
assign ctrl_bankmachine9_source_source_last = ctrl_bankmachine9_pipe_valid_source_last;
assign ctrl_bankmachine9_source_source_payload_we = ctrl_bankmachine9_pipe_valid_source_payload_we;
assign ctrl_bankmachine9_source_source_payload_addr = ctrl_bankmachine9_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_40;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine9_req_wdata_ready <= 1'd0;
	ctrl_bankmachine9_req_rdata_valid <= 1'd0;
	ctrl_bankmachine9_refresh_gnt <= 1'd0;
	ctrl_bankmachine9_cmd_valid <= 1'd0;
	ctrl_bankmachine9_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine9_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine9_cmd_payload_we <= 1'd0;
	ctrl_bankmachine9_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine9_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine9_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine9_row_open <= 1'd0;
	ctrl_bankmachine9_row_close <= 1'd0;
	ctrl_bankmachine9_row_col_n_addr_sel <= 1'd0;
	bankmachine9_next_state <= 4'd0;
	bankmachine9_next_state <= bankmachine9_state;
	case (bankmachine9_state)
		1'd1: begin
			if (((ctrl_bankmachine9_twtpcon_ready & ctrl_bankmachine9_trtpcon_ready) & ctrl_bankmachine9_trascon_ready)) begin
				ctrl_bankmachine9_cmd_valid <= 1'd1;
				if (ctrl_bankmachine9_cmd_ready) begin
					bankmachine9_next_state <= 3'd5;
				end
				ctrl_bankmachine9_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine9_cmd_payload_we <= 1'd1;
				ctrl_bankmachine9_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine9_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine9_twtpcon_ready & ctrl_bankmachine9_trtpcon_ready) & ctrl_bankmachine9_trascon_ready)) begin
				bankmachine9_next_state <= 3'd5;
			end
			ctrl_bankmachine9_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine9_trccon_ready) begin
				ctrl_bankmachine9_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine9_row_open <= 1'd1;
				ctrl_bankmachine9_cmd_valid <= 1'd1;
				ctrl_bankmachine9_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine9_cmd_ready) begin
					bankmachine9_next_state <= 4'd8;
				end
				ctrl_bankmachine9_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine9_twtpcon_ready & ctrl_bankmachine9_trtpcon_ready) & ctrl_bankmachine9_trascon_ready)) begin
				ctrl_bankmachine9_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine9_row_close <= 1'd1;
			ctrl_bankmachine9_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine9_refresh_req)) begin
				bankmachine9_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine9_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine9_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine9_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine9_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine9_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine9_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine9_refresh_req) begin
				bankmachine9_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine9_source_source_valid) begin
					if (ctrl_bankmachine9_row_opened) begin
						if (ctrl_bankmachine9_row_hit) begin
							ctrl_bankmachine9_cmd_valid <= 1'd1;
							if (ctrl_bankmachine9_source_source_payload_we) begin
								ctrl_bankmachine9_req_wdata_ready <= ctrl_bankmachine9_cmd_ready;
								ctrl_bankmachine9_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine9_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine9_req_rdata_valid <= ctrl_bankmachine9_cmd_ready;
								ctrl_bankmachine9_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine9_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine9_cmd_ready & ctrl_bankmachine9_auto_precharge)) begin
								bankmachine9_next_state <= 2'd2;
							end
						end else begin
							bankmachine9_next_state <= 1'd1;
						end
					end else begin
						bankmachine9_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_40 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine10_sink_valid = ctrl_bankmachine10_req_valid;
assign ctrl_bankmachine10_req_ready = ctrl_bankmachine10_sink_ready;
assign ctrl_bankmachine10_sink_payload_we = ctrl_bankmachine10_req_we;
assign ctrl_bankmachine10_sink_payload_addr = ctrl_bankmachine10_req_addr;
assign ctrl_bankmachine10_sink_sink_valid = ctrl_bankmachine10_source_valid;
assign ctrl_bankmachine10_source_ready = ctrl_bankmachine10_sink_sink_ready;
assign ctrl_bankmachine10_sink_sink_first = ctrl_bankmachine10_source_first;
assign ctrl_bankmachine10_sink_sink_last = ctrl_bankmachine10_source_last;
assign ctrl_bankmachine10_sink_sink_payload_we = ctrl_bankmachine10_source_payload_we;
assign ctrl_bankmachine10_sink_sink_payload_addr = ctrl_bankmachine10_source_payload_addr;
assign ctrl_bankmachine10_source_source_ready = (ctrl_bankmachine10_req_wdata_ready | ctrl_bankmachine10_req_rdata_valid);
assign ctrl_bankmachine10_req_lock = (ctrl_bankmachine10_source_valid | ctrl_bankmachine10_source_source_valid);
assign ctrl_bankmachine10_row_hit = (ctrl_bankmachine10_row == ctrl_bankmachine10_source_source_payload_addr[21:7]);
assign ctrl_bankmachine10_cmd_payload_ba = 4'd10;

// synthesis translate_off
reg dummy_d_41;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine10_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine10_row_col_n_addr_sel) begin
		ctrl_bankmachine10_cmd_payload_a <= ctrl_bankmachine10_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine10_cmd_payload_a <= ((ctrl_bankmachine10_auto_precharge <<< 4'd10) | {ctrl_bankmachine10_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_41 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine10_twtpcon_valid = ((ctrl_bankmachine10_cmd_valid & ctrl_bankmachine10_cmd_ready) & ctrl_bankmachine10_cmd_payload_is_write);
assign ctrl_bankmachine10_trccon_valid = ((ctrl_bankmachine10_cmd_valid & ctrl_bankmachine10_cmd_ready) & ctrl_bankmachine10_row_open);
assign ctrl_bankmachine10_trascon_valid = ((ctrl_bankmachine10_cmd_valid & ctrl_bankmachine10_cmd_ready) & ctrl_bankmachine10_row_open);
assign ctrl_bankmachine10_trtpcon_valid = ((ctrl_bankmachine10_cmd_valid & ctrl_bankmachine10_cmd_ready) & ctrl_bankmachine10_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_42;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine10_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine10_source_valid & ctrl_bankmachine10_source_source_valid)) begin
		if ((ctrl_bankmachine10_source_payload_addr[21:7] != ctrl_bankmachine10_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine10_auto_precharge <= (ctrl_bankmachine10_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_42 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine10_syncfifo10_din = {ctrl_bankmachine10_fifo_in_last, ctrl_bankmachine10_fifo_in_first, ctrl_bankmachine10_fifo_in_payload_addr, ctrl_bankmachine10_fifo_in_payload_we};
assign {ctrl_bankmachine10_fifo_out_last, ctrl_bankmachine10_fifo_out_first, ctrl_bankmachine10_fifo_out_payload_addr, ctrl_bankmachine10_fifo_out_payload_we} = ctrl_bankmachine10_syncfifo10_dout;
assign ctrl_bankmachine10_sink_ready = ctrl_bankmachine10_syncfifo10_writable;
assign ctrl_bankmachine10_syncfifo10_we = ctrl_bankmachine10_sink_valid;
assign ctrl_bankmachine10_fifo_in_first = ctrl_bankmachine10_sink_first;
assign ctrl_bankmachine10_fifo_in_last = ctrl_bankmachine10_sink_last;
assign ctrl_bankmachine10_fifo_in_payload_we = ctrl_bankmachine10_sink_payload_we;
assign ctrl_bankmachine10_fifo_in_payload_addr = ctrl_bankmachine10_sink_payload_addr;
assign ctrl_bankmachine10_source_valid = ctrl_bankmachine10_syncfifo10_readable;
assign ctrl_bankmachine10_source_first = ctrl_bankmachine10_fifo_out_first;
assign ctrl_bankmachine10_source_last = ctrl_bankmachine10_fifo_out_last;
assign ctrl_bankmachine10_source_payload_we = ctrl_bankmachine10_fifo_out_payload_we;
assign ctrl_bankmachine10_source_payload_addr = ctrl_bankmachine10_fifo_out_payload_addr;
assign ctrl_bankmachine10_syncfifo10_re = ctrl_bankmachine10_source_ready;

// synthesis translate_off
reg dummy_d_43;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine10_wrport_adr <= 3'd0;
	if (ctrl_bankmachine10_replace) begin
		ctrl_bankmachine10_wrport_adr <= (ctrl_bankmachine10_produce - 1'd1);
	end else begin
		ctrl_bankmachine10_wrport_adr <= ctrl_bankmachine10_produce;
	end
// synthesis translate_off
	dummy_d_43 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine10_wrport_dat_w = ctrl_bankmachine10_syncfifo10_din;
assign ctrl_bankmachine10_wrport_we = (ctrl_bankmachine10_syncfifo10_we & (ctrl_bankmachine10_syncfifo10_writable | ctrl_bankmachine10_replace));
assign ctrl_bankmachine10_do_read = (ctrl_bankmachine10_syncfifo10_readable & ctrl_bankmachine10_syncfifo10_re);
assign ctrl_bankmachine10_rdport_adr = ctrl_bankmachine10_consume;
assign ctrl_bankmachine10_syncfifo10_dout = ctrl_bankmachine10_rdport_dat_r;
assign ctrl_bankmachine10_syncfifo10_writable = (ctrl_bankmachine10_level != 4'd8);
assign ctrl_bankmachine10_syncfifo10_readable = (ctrl_bankmachine10_level != 1'd0);
assign ctrl_bankmachine10_pipe_valid_sink_ready = ((~ctrl_bankmachine10_pipe_valid_source_valid) | ctrl_bankmachine10_pipe_valid_source_ready);
assign ctrl_bankmachine10_pipe_valid_sink_valid = ctrl_bankmachine10_sink_sink_valid;
assign ctrl_bankmachine10_sink_sink_ready = ctrl_bankmachine10_pipe_valid_sink_ready;
assign ctrl_bankmachine10_pipe_valid_sink_first = ctrl_bankmachine10_sink_sink_first;
assign ctrl_bankmachine10_pipe_valid_sink_last = ctrl_bankmachine10_sink_sink_last;
assign ctrl_bankmachine10_pipe_valid_sink_payload_we = ctrl_bankmachine10_sink_sink_payload_we;
assign ctrl_bankmachine10_pipe_valid_sink_payload_addr = ctrl_bankmachine10_sink_sink_payload_addr;
assign ctrl_bankmachine10_source_source_valid = ctrl_bankmachine10_pipe_valid_source_valid;
assign ctrl_bankmachine10_pipe_valid_source_ready = ctrl_bankmachine10_source_source_ready;
assign ctrl_bankmachine10_source_source_first = ctrl_bankmachine10_pipe_valid_source_first;
assign ctrl_bankmachine10_source_source_last = ctrl_bankmachine10_pipe_valid_source_last;
assign ctrl_bankmachine10_source_source_payload_we = ctrl_bankmachine10_pipe_valid_source_payload_we;
assign ctrl_bankmachine10_source_source_payload_addr = ctrl_bankmachine10_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_44;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine10_req_wdata_ready <= 1'd0;
	ctrl_bankmachine10_req_rdata_valid <= 1'd0;
	ctrl_bankmachine10_refresh_gnt <= 1'd0;
	ctrl_bankmachine10_cmd_valid <= 1'd0;
	ctrl_bankmachine10_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine10_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine10_cmd_payload_we <= 1'd0;
	ctrl_bankmachine10_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine10_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine10_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine10_row_open <= 1'd0;
	ctrl_bankmachine10_row_close <= 1'd0;
	ctrl_bankmachine10_row_col_n_addr_sel <= 1'd0;
	bankmachine10_next_state <= 4'd0;
	bankmachine10_next_state <= bankmachine10_state;
	case (bankmachine10_state)
		1'd1: begin
			if (((ctrl_bankmachine10_twtpcon_ready & ctrl_bankmachine10_trtpcon_ready) & ctrl_bankmachine10_trascon_ready)) begin
				ctrl_bankmachine10_cmd_valid <= 1'd1;
				if (ctrl_bankmachine10_cmd_ready) begin
					bankmachine10_next_state <= 3'd5;
				end
				ctrl_bankmachine10_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine10_cmd_payload_we <= 1'd1;
				ctrl_bankmachine10_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine10_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine10_twtpcon_ready & ctrl_bankmachine10_trtpcon_ready) & ctrl_bankmachine10_trascon_ready)) begin
				bankmachine10_next_state <= 3'd5;
			end
			ctrl_bankmachine10_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine10_trccon_ready) begin
				ctrl_bankmachine10_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine10_row_open <= 1'd1;
				ctrl_bankmachine10_cmd_valid <= 1'd1;
				ctrl_bankmachine10_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine10_cmd_ready) begin
					bankmachine10_next_state <= 4'd8;
				end
				ctrl_bankmachine10_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine10_twtpcon_ready & ctrl_bankmachine10_trtpcon_ready) & ctrl_bankmachine10_trascon_ready)) begin
				ctrl_bankmachine10_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine10_row_close <= 1'd1;
			ctrl_bankmachine10_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine10_refresh_req)) begin
				bankmachine10_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine10_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine10_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine10_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine10_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine10_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine10_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine10_refresh_req) begin
				bankmachine10_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine10_source_source_valid) begin
					if (ctrl_bankmachine10_row_opened) begin
						if (ctrl_bankmachine10_row_hit) begin
							ctrl_bankmachine10_cmd_valid <= 1'd1;
							if (ctrl_bankmachine10_source_source_payload_we) begin
								ctrl_bankmachine10_req_wdata_ready <= ctrl_bankmachine10_cmd_ready;
								ctrl_bankmachine10_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine10_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine10_req_rdata_valid <= ctrl_bankmachine10_cmd_ready;
								ctrl_bankmachine10_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine10_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine10_cmd_ready & ctrl_bankmachine10_auto_precharge)) begin
								bankmachine10_next_state <= 2'd2;
							end
						end else begin
							bankmachine10_next_state <= 1'd1;
						end
					end else begin
						bankmachine10_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_44 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine11_sink_valid = ctrl_bankmachine11_req_valid;
assign ctrl_bankmachine11_req_ready = ctrl_bankmachine11_sink_ready;
assign ctrl_bankmachine11_sink_payload_we = ctrl_bankmachine11_req_we;
assign ctrl_bankmachine11_sink_payload_addr = ctrl_bankmachine11_req_addr;
assign ctrl_bankmachine11_sink_sink_valid = ctrl_bankmachine11_source_valid;
assign ctrl_bankmachine11_source_ready = ctrl_bankmachine11_sink_sink_ready;
assign ctrl_bankmachine11_sink_sink_first = ctrl_bankmachine11_source_first;
assign ctrl_bankmachine11_sink_sink_last = ctrl_bankmachine11_source_last;
assign ctrl_bankmachine11_sink_sink_payload_we = ctrl_bankmachine11_source_payload_we;
assign ctrl_bankmachine11_sink_sink_payload_addr = ctrl_bankmachine11_source_payload_addr;
assign ctrl_bankmachine11_source_source_ready = (ctrl_bankmachine11_req_wdata_ready | ctrl_bankmachine11_req_rdata_valid);
assign ctrl_bankmachine11_req_lock = (ctrl_bankmachine11_source_valid | ctrl_bankmachine11_source_source_valid);
assign ctrl_bankmachine11_row_hit = (ctrl_bankmachine11_row == ctrl_bankmachine11_source_source_payload_addr[21:7]);
assign ctrl_bankmachine11_cmd_payload_ba = 4'd11;

// synthesis translate_off
reg dummy_d_45;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine11_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine11_row_col_n_addr_sel) begin
		ctrl_bankmachine11_cmd_payload_a <= ctrl_bankmachine11_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine11_cmd_payload_a <= ((ctrl_bankmachine11_auto_precharge <<< 4'd10) | {ctrl_bankmachine11_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_45 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine11_twtpcon_valid = ((ctrl_bankmachine11_cmd_valid & ctrl_bankmachine11_cmd_ready) & ctrl_bankmachine11_cmd_payload_is_write);
assign ctrl_bankmachine11_trccon_valid = ((ctrl_bankmachine11_cmd_valid & ctrl_bankmachine11_cmd_ready) & ctrl_bankmachine11_row_open);
assign ctrl_bankmachine11_trascon_valid = ((ctrl_bankmachine11_cmd_valid & ctrl_bankmachine11_cmd_ready) & ctrl_bankmachine11_row_open);
assign ctrl_bankmachine11_trtpcon_valid = ((ctrl_bankmachine11_cmd_valid & ctrl_bankmachine11_cmd_ready) & ctrl_bankmachine11_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_46;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine11_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine11_source_valid & ctrl_bankmachine11_source_source_valid)) begin
		if ((ctrl_bankmachine11_source_payload_addr[21:7] != ctrl_bankmachine11_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine11_auto_precharge <= (ctrl_bankmachine11_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_46 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine11_syncfifo11_din = {ctrl_bankmachine11_fifo_in_last, ctrl_bankmachine11_fifo_in_first, ctrl_bankmachine11_fifo_in_payload_addr, ctrl_bankmachine11_fifo_in_payload_we};
assign {ctrl_bankmachine11_fifo_out_last, ctrl_bankmachine11_fifo_out_first, ctrl_bankmachine11_fifo_out_payload_addr, ctrl_bankmachine11_fifo_out_payload_we} = ctrl_bankmachine11_syncfifo11_dout;
assign ctrl_bankmachine11_sink_ready = ctrl_bankmachine11_syncfifo11_writable;
assign ctrl_bankmachine11_syncfifo11_we = ctrl_bankmachine11_sink_valid;
assign ctrl_bankmachine11_fifo_in_first = ctrl_bankmachine11_sink_first;
assign ctrl_bankmachine11_fifo_in_last = ctrl_bankmachine11_sink_last;
assign ctrl_bankmachine11_fifo_in_payload_we = ctrl_bankmachine11_sink_payload_we;
assign ctrl_bankmachine11_fifo_in_payload_addr = ctrl_bankmachine11_sink_payload_addr;
assign ctrl_bankmachine11_source_valid = ctrl_bankmachine11_syncfifo11_readable;
assign ctrl_bankmachine11_source_first = ctrl_bankmachine11_fifo_out_first;
assign ctrl_bankmachine11_source_last = ctrl_bankmachine11_fifo_out_last;
assign ctrl_bankmachine11_source_payload_we = ctrl_bankmachine11_fifo_out_payload_we;
assign ctrl_bankmachine11_source_payload_addr = ctrl_bankmachine11_fifo_out_payload_addr;
assign ctrl_bankmachine11_syncfifo11_re = ctrl_bankmachine11_source_ready;

// synthesis translate_off
reg dummy_d_47;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine11_wrport_adr <= 3'd0;
	if (ctrl_bankmachine11_replace) begin
		ctrl_bankmachine11_wrport_adr <= (ctrl_bankmachine11_produce - 1'd1);
	end else begin
		ctrl_bankmachine11_wrport_adr <= ctrl_bankmachine11_produce;
	end
// synthesis translate_off
	dummy_d_47 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine11_wrport_dat_w = ctrl_bankmachine11_syncfifo11_din;
assign ctrl_bankmachine11_wrport_we = (ctrl_bankmachine11_syncfifo11_we & (ctrl_bankmachine11_syncfifo11_writable | ctrl_bankmachine11_replace));
assign ctrl_bankmachine11_do_read = (ctrl_bankmachine11_syncfifo11_readable & ctrl_bankmachine11_syncfifo11_re);
assign ctrl_bankmachine11_rdport_adr = ctrl_bankmachine11_consume;
assign ctrl_bankmachine11_syncfifo11_dout = ctrl_bankmachine11_rdport_dat_r;
assign ctrl_bankmachine11_syncfifo11_writable = (ctrl_bankmachine11_level != 4'd8);
assign ctrl_bankmachine11_syncfifo11_readable = (ctrl_bankmachine11_level != 1'd0);
assign ctrl_bankmachine11_pipe_valid_sink_ready = ((~ctrl_bankmachine11_pipe_valid_source_valid) | ctrl_bankmachine11_pipe_valid_source_ready);
assign ctrl_bankmachine11_pipe_valid_sink_valid = ctrl_bankmachine11_sink_sink_valid;
assign ctrl_bankmachine11_sink_sink_ready = ctrl_bankmachine11_pipe_valid_sink_ready;
assign ctrl_bankmachine11_pipe_valid_sink_first = ctrl_bankmachine11_sink_sink_first;
assign ctrl_bankmachine11_pipe_valid_sink_last = ctrl_bankmachine11_sink_sink_last;
assign ctrl_bankmachine11_pipe_valid_sink_payload_we = ctrl_bankmachine11_sink_sink_payload_we;
assign ctrl_bankmachine11_pipe_valid_sink_payload_addr = ctrl_bankmachine11_sink_sink_payload_addr;
assign ctrl_bankmachine11_source_source_valid = ctrl_bankmachine11_pipe_valid_source_valid;
assign ctrl_bankmachine11_pipe_valid_source_ready = ctrl_bankmachine11_source_source_ready;
assign ctrl_bankmachine11_source_source_first = ctrl_bankmachine11_pipe_valid_source_first;
assign ctrl_bankmachine11_source_source_last = ctrl_bankmachine11_pipe_valid_source_last;
assign ctrl_bankmachine11_source_source_payload_we = ctrl_bankmachine11_pipe_valid_source_payload_we;
assign ctrl_bankmachine11_source_source_payload_addr = ctrl_bankmachine11_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_48;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine11_req_wdata_ready <= 1'd0;
	ctrl_bankmachine11_req_rdata_valid <= 1'd0;
	ctrl_bankmachine11_refresh_gnt <= 1'd0;
	ctrl_bankmachine11_cmd_valid <= 1'd0;
	ctrl_bankmachine11_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine11_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine11_cmd_payload_we <= 1'd0;
	ctrl_bankmachine11_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine11_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine11_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine11_row_open <= 1'd0;
	ctrl_bankmachine11_row_close <= 1'd0;
	ctrl_bankmachine11_row_col_n_addr_sel <= 1'd0;
	bankmachine11_next_state <= 4'd0;
	bankmachine11_next_state <= bankmachine11_state;
	case (bankmachine11_state)
		1'd1: begin
			if (((ctrl_bankmachine11_twtpcon_ready & ctrl_bankmachine11_trtpcon_ready) & ctrl_bankmachine11_trascon_ready)) begin
				ctrl_bankmachine11_cmd_valid <= 1'd1;
				if (ctrl_bankmachine11_cmd_ready) begin
					bankmachine11_next_state <= 3'd5;
				end
				ctrl_bankmachine11_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine11_cmd_payload_we <= 1'd1;
				ctrl_bankmachine11_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine11_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine11_twtpcon_ready & ctrl_bankmachine11_trtpcon_ready) & ctrl_bankmachine11_trascon_ready)) begin
				bankmachine11_next_state <= 3'd5;
			end
			ctrl_bankmachine11_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine11_trccon_ready) begin
				ctrl_bankmachine11_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine11_row_open <= 1'd1;
				ctrl_bankmachine11_cmd_valid <= 1'd1;
				ctrl_bankmachine11_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine11_cmd_ready) begin
					bankmachine11_next_state <= 4'd8;
				end
				ctrl_bankmachine11_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine11_twtpcon_ready & ctrl_bankmachine11_trtpcon_ready) & ctrl_bankmachine11_trascon_ready)) begin
				ctrl_bankmachine11_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine11_row_close <= 1'd1;
			ctrl_bankmachine11_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine11_refresh_req)) begin
				bankmachine11_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine11_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine11_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine11_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine11_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine11_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine11_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine11_refresh_req) begin
				bankmachine11_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine11_source_source_valid) begin
					if (ctrl_bankmachine11_row_opened) begin
						if (ctrl_bankmachine11_row_hit) begin
							ctrl_bankmachine11_cmd_valid <= 1'd1;
							if (ctrl_bankmachine11_source_source_payload_we) begin
								ctrl_bankmachine11_req_wdata_ready <= ctrl_bankmachine11_cmd_ready;
								ctrl_bankmachine11_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine11_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine11_req_rdata_valid <= ctrl_bankmachine11_cmd_ready;
								ctrl_bankmachine11_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine11_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine11_cmd_ready & ctrl_bankmachine11_auto_precharge)) begin
								bankmachine11_next_state <= 2'd2;
							end
						end else begin
							bankmachine11_next_state <= 1'd1;
						end
					end else begin
						bankmachine11_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_48 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine12_sink_valid = ctrl_bankmachine12_req_valid;
assign ctrl_bankmachine12_req_ready = ctrl_bankmachine12_sink_ready;
assign ctrl_bankmachine12_sink_payload_we = ctrl_bankmachine12_req_we;
assign ctrl_bankmachine12_sink_payload_addr = ctrl_bankmachine12_req_addr;
assign ctrl_bankmachine12_sink_sink_valid = ctrl_bankmachine12_source_valid;
assign ctrl_bankmachine12_source_ready = ctrl_bankmachine12_sink_sink_ready;
assign ctrl_bankmachine12_sink_sink_first = ctrl_bankmachine12_source_first;
assign ctrl_bankmachine12_sink_sink_last = ctrl_bankmachine12_source_last;
assign ctrl_bankmachine12_sink_sink_payload_we = ctrl_bankmachine12_source_payload_we;
assign ctrl_bankmachine12_sink_sink_payload_addr = ctrl_bankmachine12_source_payload_addr;
assign ctrl_bankmachine12_source_source_ready = (ctrl_bankmachine12_req_wdata_ready | ctrl_bankmachine12_req_rdata_valid);
assign ctrl_bankmachine12_req_lock = (ctrl_bankmachine12_source_valid | ctrl_bankmachine12_source_source_valid);
assign ctrl_bankmachine12_row_hit = (ctrl_bankmachine12_row == ctrl_bankmachine12_source_source_payload_addr[21:7]);
assign ctrl_bankmachine12_cmd_payload_ba = 4'd12;

// synthesis translate_off
reg dummy_d_49;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine12_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine12_row_col_n_addr_sel) begin
		ctrl_bankmachine12_cmd_payload_a <= ctrl_bankmachine12_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine12_cmd_payload_a <= ((ctrl_bankmachine12_auto_precharge <<< 4'd10) | {ctrl_bankmachine12_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_49 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine12_twtpcon_valid = ((ctrl_bankmachine12_cmd_valid & ctrl_bankmachine12_cmd_ready) & ctrl_bankmachine12_cmd_payload_is_write);
assign ctrl_bankmachine12_trccon_valid = ((ctrl_bankmachine12_cmd_valid & ctrl_bankmachine12_cmd_ready) & ctrl_bankmachine12_row_open);
assign ctrl_bankmachine12_trascon_valid = ((ctrl_bankmachine12_cmd_valid & ctrl_bankmachine12_cmd_ready) & ctrl_bankmachine12_row_open);
assign ctrl_bankmachine12_trtpcon_valid = ((ctrl_bankmachine12_cmd_valid & ctrl_bankmachine12_cmd_ready) & ctrl_bankmachine12_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_50;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine12_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine12_source_valid & ctrl_bankmachine12_source_source_valid)) begin
		if ((ctrl_bankmachine12_source_payload_addr[21:7] != ctrl_bankmachine12_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine12_auto_precharge <= (ctrl_bankmachine12_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_50 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine12_syncfifo12_din = {ctrl_bankmachine12_fifo_in_last, ctrl_bankmachine12_fifo_in_first, ctrl_bankmachine12_fifo_in_payload_addr, ctrl_bankmachine12_fifo_in_payload_we};
assign {ctrl_bankmachine12_fifo_out_last, ctrl_bankmachine12_fifo_out_first, ctrl_bankmachine12_fifo_out_payload_addr, ctrl_bankmachine12_fifo_out_payload_we} = ctrl_bankmachine12_syncfifo12_dout;
assign ctrl_bankmachine12_sink_ready = ctrl_bankmachine12_syncfifo12_writable;
assign ctrl_bankmachine12_syncfifo12_we = ctrl_bankmachine12_sink_valid;
assign ctrl_bankmachine12_fifo_in_first = ctrl_bankmachine12_sink_first;
assign ctrl_bankmachine12_fifo_in_last = ctrl_bankmachine12_sink_last;
assign ctrl_bankmachine12_fifo_in_payload_we = ctrl_bankmachine12_sink_payload_we;
assign ctrl_bankmachine12_fifo_in_payload_addr = ctrl_bankmachine12_sink_payload_addr;
assign ctrl_bankmachine12_source_valid = ctrl_bankmachine12_syncfifo12_readable;
assign ctrl_bankmachine12_source_first = ctrl_bankmachine12_fifo_out_first;
assign ctrl_bankmachine12_source_last = ctrl_bankmachine12_fifo_out_last;
assign ctrl_bankmachine12_source_payload_we = ctrl_bankmachine12_fifo_out_payload_we;
assign ctrl_bankmachine12_source_payload_addr = ctrl_bankmachine12_fifo_out_payload_addr;
assign ctrl_bankmachine12_syncfifo12_re = ctrl_bankmachine12_source_ready;

// synthesis translate_off
reg dummy_d_51;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine12_wrport_adr <= 3'd0;
	if (ctrl_bankmachine12_replace) begin
		ctrl_bankmachine12_wrport_adr <= (ctrl_bankmachine12_produce - 1'd1);
	end else begin
		ctrl_bankmachine12_wrport_adr <= ctrl_bankmachine12_produce;
	end
// synthesis translate_off
	dummy_d_51 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine12_wrport_dat_w = ctrl_bankmachine12_syncfifo12_din;
assign ctrl_bankmachine12_wrport_we = (ctrl_bankmachine12_syncfifo12_we & (ctrl_bankmachine12_syncfifo12_writable | ctrl_bankmachine12_replace));
assign ctrl_bankmachine12_do_read = (ctrl_bankmachine12_syncfifo12_readable & ctrl_bankmachine12_syncfifo12_re);
assign ctrl_bankmachine12_rdport_adr = ctrl_bankmachine12_consume;
assign ctrl_bankmachine12_syncfifo12_dout = ctrl_bankmachine12_rdport_dat_r;
assign ctrl_bankmachine12_syncfifo12_writable = (ctrl_bankmachine12_level != 4'd8);
assign ctrl_bankmachine12_syncfifo12_readable = (ctrl_bankmachine12_level != 1'd0);
assign ctrl_bankmachine12_pipe_valid_sink_ready = ((~ctrl_bankmachine12_pipe_valid_source_valid) | ctrl_bankmachine12_pipe_valid_source_ready);
assign ctrl_bankmachine12_pipe_valid_sink_valid = ctrl_bankmachine12_sink_sink_valid;
assign ctrl_bankmachine12_sink_sink_ready = ctrl_bankmachine12_pipe_valid_sink_ready;
assign ctrl_bankmachine12_pipe_valid_sink_first = ctrl_bankmachine12_sink_sink_first;
assign ctrl_bankmachine12_pipe_valid_sink_last = ctrl_bankmachine12_sink_sink_last;
assign ctrl_bankmachine12_pipe_valid_sink_payload_we = ctrl_bankmachine12_sink_sink_payload_we;
assign ctrl_bankmachine12_pipe_valid_sink_payload_addr = ctrl_bankmachine12_sink_sink_payload_addr;
assign ctrl_bankmachine12_source_source_valid = ctrl_bankmachine12_pipe_valid_source_valid;
assign ctrl_bankmachine12_pipe_valid_source_ready = ctrl_bankmachine12_source_source_ready;
assign ctrl_bankmachine12_source_source_first = ctrl_bankmachine12_pipe_valid_source_first;
assign ctrl_bankmachine12_source_source_last = ctrl_bankmachine12_pipe_valid_source_last;
assign ctrl_bankmachine12_source_source_payload_we = ctrl_bankmachine12_pipe_valid_source_payload_we;
assign ctrl_bankmachine12_source_source_payload_addr = ctrl_bankmachine12_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_52;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine12_req_wdata_ready <= 1'd0;
	ctrl_bankmachine12_req_rdata_valid <= 1'd0;
	ctrl_bankmachine12_refresh_gnt <= 1'd0;
	ctrl_bankmachine12_cmd_valid <= 1'd0;
	ctrl_bankmachine12_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine12_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine12_cmd_payload_we <= 1'd0;
	ctrl_bankmachine12_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine12_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine12_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine12_row_open <= 1'd0;
	ctrl_bankmachine12_row_close <= 1'd0;
	ctrl_bankmachine12_row_col_n_addr_sel <= 1'd0;
	bankmachine12_next_state <= 4'd0;
	bankmachine12_next_state <= bankmachine12_state;
	case (bankmachine12_state)
		1'd1: begin
			if (((ctrl_bankmachine12_twtpcon_ready & ctrl_bankmachine12_trtpcon_ready) & ctrl_bankmachine12_trascon_ready)) begin
				ctrl_bankmachine12_cmd_valid <= 1'd1;
				if (ctrl_bankmachine12_cmd_ready) begin
					bankmachine12_next_state <= 3'd5;
				end
				ctrl_bankmachine12_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine12_cmd_payload_we <= 1'd1;
				ctrl_bankmachine12_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine12_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine12_twtpcon_ready & ctrl_bankmachine12_trtpcon_ready) & ctrl_bankmachine12_trascon_ready)) begin
				bankmachine12_next_state <= 3'd5;
			end
			ctrl_bankmachine12_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine12_trccon_ready) begin
				ctrl_bankmachine12_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine12_row_open <= 1'd1;
				ctrl_bankmachine12_cmd_valid <= 1'd1;
				ctrl_bankmachine12_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine12_cmd_ready) begin
					bankmachine12_next_state <= 4'd8;
				end
				ctrl_bankmachine12_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine12_twtpcon_ready & ctrl_bankmachine12_trtpcon_ready) & ctrl_bankmachine12_trascon_ready)) begin
				ctrl_bankmachine12_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine12_row_close <= 1'd1;
			ctrl_bankmachine12_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine12_refresh_req)) begin
				bankmachine12_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine12_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine12_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine12_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine12_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine12_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine12_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine12_refresh_req) begin
				bankmachine12_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine12_source_source_valid) begin
					if (ctrl_bankmachine12_row_opened) begin
						if (ctrl_bankmachine12_row_hit) begin
							ctrl_bankmachine12_cmd_valid <= 1'd1;
							if (ctrl_bankmachine12_source_source_payload_we) begin
								ctrl_bankmachine12_req_wdata_ready <= ctrl_bankmachine12_cmd_ready;
								ctrl_bankmachine12_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine12_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine12_req_rdata_valid <= ctrl_bankmachine12_cmd_ready;
								ctrl_bankmachine12_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine12_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine12_cmd_ready & ctrl_bankmachine12_auto_precharge)) begin
								bankmachine12_next_state <= 2'd2;
							end
						end else begin
							bankmachine12_next_state <= 1'd1;
						end
					end else begin
						bankmachine12_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_52 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine13_sink_valid = ctrl_bankmachine13_req_valid;
assign ctrl_bankmachine13_req_ready = ctrl_bankmachine13_sink_ready;
assign ctrl_bankmachine13_sink_payload_we = ctrl_bankmachine13_req_we;
assign ctrl_bankmachine13_sink_payload_addr = ctrl_bankmachine13_req_addr;
assign ctrl_bankmachine13_sink_sink_valid = ctrl_bankmachine13_source_valid;
assign ctrl_bankmachine13_source_ready = ctrl_bankmachine13_sink_sink_ready;
assign ctrl_bankmachine13_sink_sink_first = ctrl_bankmachine13_source_first;
assign ctrl_bankmachine13_sink_sink_last = ctrl_bankmachine13_source_last;
assign ctrl_bankmachine13_sink_sink_payload_we = ctrl_bankmachine13_source_payload_we;
assign ctrl_bankmachine13_sink_sink_payload_addr = ctrl_bankmachine13_source_payload_addr;
assign ctrl_bankmachine13_source_source_ready = (ctrl_bankmachine13_req_wdata_ready | ctrl_bankmachine13_req_rdata_valid);
assign ctrl_bankmachine13_req_lock = (ctrl_bankmachine13_source_valid | ctrl_bankmachine13_source_source_valid);
assign ctrl_bankmachine13_row_hit = (ctrl_bankmachine13_row == ctrl_bankmachine13_source_source_payload_addr[21:7]);
assign ctrl_bankmachine13_cmd_payload_ba = 4'd13;

// synthesis translate_off
reg dummy_d_53;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine13_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine13_row_col_n_addr_sel) begin
		ctrl_bankmachine13_cmd_payload_a <= ctrl_bankmachine13_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine13_cmd_payload_a <= ((ctrl_bankmachine13_auto_precharge <<< 4'd10) | {ctrl_bankmachine13_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_53 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine13_twtpcon_valid = ((ctrl_bankmachine13_cmd_valid & ctrl_bankmachine13_cmd_ready) & ctrl_bankmachine13_cmd_payload_is_write);
assign ctrl_bankmachine13_trccon_valid = ((ctrl_bankmachine13_cmd_valid & ctrl_bankmachine13_cmd_ready) & ctrl_bankmachine13_row_open);
assign ctrl_bankmachine13_trascon_valid = ((ctrl_bankmachine13_cmd_valid & ctrl_bankmachine13_cmd_ready) & ctrl_bankmachine13_row_open);
assign ctrl_bankmachine13_trtpcon_valid = ((ctrl_bankmachine13_cmd_valid & ctrl_bankmachine13_cmd_ready) & ctrl_bankmachine13_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_54;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine13_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine13_source_valid & ctrl_bankmachine13_source_source_valid)) begin
		if ((ctrl_bankmachine13_source_payload_addr[21:7] != ctrl_bankmachine13_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine13_auto_precharge <= (ctrl_bankmachine13_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_54 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine13_syncfifo13_din = {ctrl_bankmachine13_fifo_in_last, ctrl_bankmachine13_fifo_in_first, ctrl_bankmachine13_fifo_in_payload_addr, ctrl_bankmachine13_fifo_in_payload_we};
assign {ctrl_bankmachine13_fifo_out_last, ctrl_bankmachine13_fifo_out_first, ctrl_bankmachine13_fifo_out_payload_addr, ctrl_bankmachine13_fifo_out_payload_we} = ctrl_bankmachine13_syncfifo13_dout;
assign ctrl_bankmachine13_sink_ready = ctrl_bankmachine13_syncfifo13_writable;
assign ctrl_bankmachine13_syncfifo13_we = ctrl_bankmachine13_sink_valid;
assign ctrl_bankmachine13_fifo_in_first = ctrl_bankmachine13_sink_first;
assign ctrl_bankmachine13_fifo_in_last = ctrl_bankmachine13_sink_last;
assign ctrl_bankmachine13_fifo_in_payload_we = ctrl_bankmachine13_sink_payload_we;
assign ctrl_bankmachine13_fifo_in_payload_addr = ctrl_bankmachine13_sink_payload_addr;
assign ctrl_bankmachine13_source_valid = ctrl_bankmachine13_syncfifo13_readable;
assign ctrl_bankmachine13_source_first = ctrl_bankmachine13_fifo_out_first;
assign ctrl_bankmachine13_source_last = ctrl_bankmachine13_fifo_out_last;
assign ctrl_bankmachine13_source_payload_we = ctrl_bankmachine13_fifo_out_payload_we;
assign ctrl_bankmachine13_source_payload_addr = ctrl_bankmachine13_fifo_out_payload_addr;
assign ctrl_bankmachine13_syncfifo13_re = ctrl_bankmachine13_source_ready;

// synthesis translate_off
reg dummy_d_55;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine13_wrport_adr <= 3'd0;
	if (ctrl_bankmachine13_replace) begin
		ctrl_bankmachine13_wrport_adr <= (ctrl_bankmachine13_produce - 1'd1);
	end else begin
		ctrl_bankmachine13_wrport_adr <= ctrl_bankmachine13_produce;
	end
// synthesis translate_off
	dummy_d_55 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine13_wrport_dat_w = ctrl_bankmachine13_syncfifo13_din;
assign ctrl_bankmachine13_wrport_we = (ctrl_bankmachine13_syncfifo13_we & (ctrl_bankmachine13_syncfifo13_writable | ctrl_bankmachine13_replace));
assign ctrl_bankmachine13_do_read = (ctrl_bankmachine13_syncfifo13_readable & ctrl_bankmachine13_syncfifo13_re);
assign ctrl_bankmachine13_rdport_adr = ctrl_bankmachine13_consume;
assign ctrl_bankmachine13_syncfifo13_dout = ctrl_bankmachine13_rdport_dat_r;
assign ctrl_bankmachine13_syncfifo13_writable = (ctrl_bankmachine13_level != 4'd8);
assign ctrl_bankmachine13_syncfifo13_readable = (ctrl_bankmachine13_level != 1'd0);
assign ctrl_bankmachine13_pipe_valid_sink_ready = ((~ctrl_bankmachine13_pipe_valid_source_valid) | ctrl_bankmachine13_pipe_valid_source_ready);
assign ctrl_bankmachine13_pipe_valid_sink_valid = ctrl_bankmachine13_sink_sink_valid;
assign ctrl_bankmachine13_sink_sink_ready = ctrl_bankmachine13_pipe_valid_sink_ready;
assign ctrl_bankmachine13_pipe_valid_sink_first = ctrl_bankmachine13_sink_sink_first;
assign ctrl_bankmachine13_pipe_valid_sink_last = ctrl_bankmachine13_sink_sink_last;
assign ctrl_bankmachine13_pipe_valid_sink_payload_we = ctrl_bankmachine13_sink_sink_payload_we;
assign ctrl_bankmachine13_pipe_valid_sink_payload_addr = ctrl_bankmachine13_sink_sink_payload_addr;
assign ctrl_bankmachine13_source_source_valid = ctrl_bankmachine13_pipe_valid_source_valid;
assign ctrl_bankmachine13_pipe_valid_source_ready = ctrl_bankmachine13_source_source_ready;
assign ctrl_bankmachine13_source_source_first = ctrl_bankmachine13_pipe_valid_source_first;
assign ctrl_bankmachine13_source_source_last = ctrl_bankmachine13_pipe_valid_source_last;
assign ctrl_bankmachine13_source_source_payload_we = ctrl_bankmachine13_pipe_valid_source_payload_we;
assign ctrl_bankmachine13_source_source_payload_addr = ctrl_bankmachine13_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_56;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine13_req_wdata_ready <= 1'd0;
	ctrl_bankmachine13_req_rdata_valid <= 1'd0;
	ctrl_bankmachine13_refresh_gnt <= 1'd0;
	ctrl_bankmachine13_cmd_valid <= 1'd0;
	ctrl_bankmachine13_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine13_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine13_cmd_payload_we <= 1'd0;
	ctrl_bankmachine13_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine13_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine13_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine13_row_open <= 1'd0;
	ctrl_bankmachine13_row_close <= 1'd0;
	ctrl_bankmachine13_row_col_n_addr_sel <= 1'd0;
	bankmachine13_next_state <= 4'd0;
	bankmachine13_next_state <= bankmachine13_state;
	case (bankmachine13_state)
		1'd1: begin
			if (((ctrl_bankmachine13_twtpcon_ready & ctrl_bankmachine13_trtpcon_ready) & ctrl_bankmachine13_trascon_ready)) begin
				ctrl_bankmachine13_cmd_valid <= 1'd1;
				if (ctrl_bankmachine13_cmd_ready) begin
					bankmachine13_next_state <= 3'd5;
				end
				ctrl_bankmachine13_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine13_cmd_payload_we <= 1'd1;
				ctrl_bankmachine13_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine13_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine13_twtpcon_ready & ctrl_bankmachine13_trtpcon_ready) & ctrl_bankmachine13_trascon_ready)) begin
				bankmachine13_next_state <= 3'd5;
			end
			ctrl_bankmachine13_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine13_trccon_ready) begin
				ctrl_bankmachine13_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine13_row_open <= 1'd1;
				ctrl_bankmachine13_cmd_valid <= 1'd1;
				ctrl_bankmachine13_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine13_cmd_ready) begin
					bankmachine13_next_state <= 4'd8;
				end
				ctrl_bankmachine13_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine13_twtpcon_ready & ctrl_bankmachine13_trtpcon_ready) & ctrl_bankmachine13_trascon_ready)) begin
				ctrl_bankmachine13_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine13_row_close <= 1'd1;
			ctrl_bankmachine13_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine13_refresh_req)) begin
				bankmachine13_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine13_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine13_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine13_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine13_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine13_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine13_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine13_refresh_req) begin
				bankmachine13_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine13_source_source_valid) begin
					if (ctrl_bankmachine13_row_opened) begin
						if (ctrl_bankmachine13_row_hit) begin
							ctrl_bankmachine13_cmd_valid <= 1'd1;
							if (ctrl_bankmachine13_source_source_payload_we) begin
								ctrl_bankmachine13_req_wdata_ready <= ctrl_bankmachine13_cmd_ready;
								ctrl_bankmachine13_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine13_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine13_req_rdata_valid <= ctrl_bankmachine13_cmd_ready;
								ctrl_bankmachine13_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine13_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine13_cmd_ready & ctrl_bankmachine13_auto_precharge)) begin
								bankmachine13_next_state <= 2'd2;
							end
						end else begin
							bankmachine13_next_state <= 1'd1;
						end
					end else begin
						bankmachine13_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_56 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine14_sink_valid = ctrl_bankmachine14_req_valid;
assign ctrl_bankmachine14_req_ready = ctrl_bankmachine14_sink_ready;
assign ctrl_bankmachine14_sink_payload_we = ctrl_bankmachine14_req_we;
assign ctrl_bankmachine14_sink_payload_addr = ctrl_bankmachine14_req_addr;
assign ctrl_bankmachine14_sink_sink_valid = ctrl_bankmachine14_source_valid;
assign ctrl_bankmachine14_source_ready = ctrl_bankmachine14_sink_sink_ready;
assign ctrl_bankmachine14_sink_sink_first = ctrl_bankmachine14_source_first;
assign ctrl_bankmachine14_sink_sink_last = ctrl_bankmachine14_source_last;
assign ctrl_bankmachine14_sink_sink_payload_we = ctrl_bankmachine14_source_payload_we;
assign ctrl_bankmachine14_sink_sink_payload_addr = ctrl_bankmachine14_source_payload_addr;
assign ctrl_bankmachine14_source_source_ready = (ctrl_bankmachine14_req_wdata_ready | ctrl_bankmachine14_req_rdata_valid);
assign ctrl_bankmachine14_req_lock = (ctrl_bankmachine14_source_valid | ctrl_bankmachine14_source_source_valid);
assign ctrl_bankmachine14_row_hit = (ctrl_bankmachine14_row == ctrl_bankmachine14_source_source_payload_addr[21:7]);
assign ctrl_bankmachine14_cmd_payload_ba = 4'd14;

// synthesis translate_off
reg dummy_d_57;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine14_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine14_row_col_n_addr_sel) begin
		ctrl_bankmachine14_cmd_payload_a <= ctrl_bankmachine14_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine14_cmd_payload_a <= ((ctrl_bankmachine14_auto_precharge <<< 4'd10) | {ctrl_bankmachine14_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_57 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine14_twtpcon_valid = ((ctrl_bankmachine14_cmd_valid & ctrl_bankmachine14_cmd_ready) & ctrl_bankmachine14_cmd_payload_is_write);
assign ctrl_bankmachine14_trccon_valid = ((ctrl_bankmachine14_cmd_valid & ctrl_bankmachine14_cmd_ready) & ctrl_bankmachine14_row_open);
assign ctrl_bankmachine14_trascon_valid = ((ctrl_bankmachine14_cmd_valid & ctrl_bankmachine14_cmd_ready) & ctrl_bankmachine14_row_open);
assign ctrl_bankmachine14_trtpcon_valid = ((ctrl_bankmachine14_cmd_valid & ctrl_bankmachine14_cmd_ready) & ctrl_bankmachine14_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_58;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine14_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine14_source_valid & ctrl_bankmachine14_source_source_valid)) begin
		if ((ctrl_bankmachine14_source_payload_addr[21:7] != ctrl_bankmachine14_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine14_auto_precharge <= (ctrl_bankmachine14_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_58 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine14_syncfifo14_din = {ctrl_bankmachine14_fifo_in_last, ctrl_bankmachine14_fifo_in_first, ctrl_bankmachine14_fifo_in_payload_addr, ctrl_bankmachine14_fifo_in_payload_we};
assign {ctrl_bankmachine14_fifo_out_last, ctrl_bankmachine14_fifo_out_first, ctrl_bankmachine14_fifo_out_payload_addr, ctrl_bankmachine14_fifo_out_payload_we} = ctrl_bankmachine14_syncfifo14_dout;
assign ctrl_bankmachine14_sink_ready = ctrl_bankmachine14_syncfifo14_writable;
assign ctrl_bankmachine14_syncfifo14_we = ctrl_bankmachine14_sink_valid;
assign ctrl_bankmachine14_fifo_in_first = ctrl_bankmachine14_sink_first;
assign ctrl_bankmachine14_fifo_in_last = ctrl_bankmachine14_sink_last;
assign ctrl_bankmachine14_fifo_in_payload_we = ctrl_bankmachine14_sink_payload_we;
assign ctrl_bankmachine14_fifo_in_payload_addr = ctrl_bankmachine14_sink_payload_addr;
assign ctrl_bankmachine14_source_valid = ctrl_bankmachine14_syncfifo14_readable;
assign ctrl_bankmachine14_source_first = ctrl_bankmachine14_fifo_out_first;
assign ctrl_bankmachine14_source_last = ctrl_bankmachine14_fifo_out_last;
assign ctrl_bankmachine14_source_payload_we = ctrl_bankmachine14_fifo_out_payload_we;
assign ctrl_bankmachine14_source_payload_addr = ctrl_bankmachine14_fifo_out_payload_addr;
assign ctrl_bankmachine14_syncfifo14_re = ctrl_bankmachine14_source_ready;

// synthesis translate_off
reg dummy_d_59;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine14_wrport_adr <= 3'd0;
	if (ctrl_bankmachine14_replace) begin
		ctrl_bankmachine14_wrport_adr <= (ctrl_bankmachine14_produce - 1'd1);
	end else begin
		ctrl_bankmachine14_wrport_adr <= ctrl_bankmachine14_produce;
	end
// synthesis translate_off
	dummy_d_59 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine14_wrport_dat_w = ctrl_bankmachine14_syncfifo14_din;
assign ctrl_bankmachine14_wrport_we = (ctrl_bankmachine14_syncfifo14_we & (ctrl_bankmachine14_syncfifo14_writable | ctrl_bankmachine14_replace));
assign ctrl_bankmachine14_do_read = (ctrl_bankmachine14_syncfifo14_readable & ctrl_bankmachine14_syncfifo14_re);
assign ctrl_bankmachine14_rdport_adr = ctrl_bankmachine14_consume;
assign ctrl_bankmachine14_syncfifo14_dout = ctrl_bankmachine14_rdport_dat_r;
assign ctrl_bankmachine14_syncfifo14_writable = (ctrl_bankmachine14_level != 4'd8);
assign ctrl_bankmachine14_syncfifo14_readable = (ctrl_bankmachine14_level != 1'd0);
assign ctrl_bankmachine14_pipe_valid_sink_ready = ((~ctrl_bankmachine14_pipe_valid_source_valid) | ctrl_bankmachine14_pipe_valid_source_ready);
assign ctrl_bankmachine14_pipe_valid_sink_valid = ctrl_bankmachine14_sink_sink_valid;
assign ctrl_bankmachine14_sink_sink_ready = ctrl_bankmachine14_pipe_valid_sink_ready;
assign ctrl_bankmachine14_pipe_valid_sink_first = ctrl_bankmachine14_sink_sink_first;
assign ctrl_bankmachine14_pipe_valid_sink_last = ctrl_bankmachine14_sink_sink_last;
assign ctrl_bankmachine14_pipe_valid_sink_payload_we = ctrl_bankmachine14_sink_sink_payload_we;
assign ctrl_bankmachine14_pipe_valid_sink_payload_addr = ctrl_bankmachine14_sink_sink_payload_addr;
assign ctrl_bankmachine14_source_source_valid = ctrl_bankmachine14_pipe_valid_source_valid;
assign ctrl_bankmachine14_pipe_valid_source_ready = ctrl_bankmachine14_source_source_ready;
assign ctrl_bankmachine14_source_source_first = ctrl_bankmachine14_pipe_valid_source_first;
assign ctrl_bankmachine14_source_source_last = ctrl_bankmachine14_pipe_valid_source_last;
assign ctrl_bankmachine14_source_source_payload_we = ctrl_bankmachine14_pipe_valid_source_payload_we;
assign ctrl_bankmachine14_source_source_payload_addr = ctrl_bankmachine14_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_60;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine14_req_wdata_ready <= 1'd0;
	ctrl_bankmachine14_req_rdata_valid <= 1'd0;
	ctrl_bankmachine14_refresh_gnt <= 1'd0;
	ctrl_bankmachine14_cmd_valid <= 1'd0;
	ctrl_bankmachine14_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine14_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine14_cmd_payload_we <= 1'd0;
	ctrl_bankmachine14_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine14_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine14_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine14_row_open <= 1'd0;
	ctrl_bankmachine14_row_close <= 1'd0;
	ctrl_bankmachine14_row_col_n_addr_sel <= 1'd0;
	bankmachine14_next_state <= 4'd0;
	bankmachine14_next_state <= bankmachine14_state;
	case (bankmachine14_state)
		1'd1: begin
			if (((ctrl_bankmachine14_twtpcon_ready & ctrl_bankmachine14_trtpcon_ready) & ctrl_bankmachine14_trascon_ready)) begin
				ctrl_bankmachine14_cmd_valid <= 1'd1;
				if (ctrl_bankmachine14_cmd_ready) begin
					bankmachine14_next_state <= 3'd5;
				end
				ctrl_bankmachine14_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine14_cmd_payload_we <= 1'd1;
				ctrl_bankmachine14_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine14_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine14_twtpcon_ready & ctrl_bankmachine14_trtpcon_ready) & ctrl_bankmachine14_trascon_ready)) begin
				bankmachine14_next_state <= 3'd5;
			end
			ctrl_bankmachine14_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine14_trccon_ready) begin
				ctrl_bankmachine14_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine14_row_open <= 1'd1;
				ctrl_bankmachine14_cmd_valid <= 1'd1;
				ctrl_bankmachine14_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine14_cmd_ready) begin
					bankmachine14_next_state <= 4'd8;
				end
				ctrl_bankmachine14_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine14_twtpcon_ready & ctrl_bankmachine14_trtpcon_ready) & ctrl_bankmachine14_trascon_ready)) begin
				ctrl_bankmachine14_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine14_row_close <= 1'd1;
			ctrl_bankmachine14_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine14_refresh_req)) begin
				bankmachine14_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine14_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine14_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine14_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine14_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine14_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine14_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine14_refresh_req) begin
				bankmachine14_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine14_source_source_valid) begin
					if (ctrl_bankmachine14_row_opened) begin
						if (ctrl_bankmachine14_row_hit) begin
							ctrl_bankmachine14_cmd_valid <= 1'd1;
							if (ctrl_bankmachine14_source_source_payload_we) begin
								ctrl_bankmachine14_req_wdata_ready <= ctrl_bankmachine14_cmd_ready;
								ctrl_bankmachine14_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine14_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine14_req_rdata_valid <= ctrl_bankmachine14_cmd_ready;
								ctrl_bankmachine14_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine14_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine14_cmd_ready & ctrl_bankmachine14_auto_precharge)) begin
								bankmachine14_next_state <= 2'd2;
							end
						end else begin
							bankmachine14_next_state <= 1'd1;
						end
					end else begin
						bankmachine14_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_60 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine15_sink_valid = ctrl_bankmachine15_req_valid;
assign ctrl_bankmachine15_req_ready = ctrl_bankmachine15_sink_ready;
assign ctrl_bankmachine15_sink_payload_we = ctrl_bankmachine15_req_we;
assign ctrl_bankmachine15_sink_payload_addr = ctrl_bankmachine15_req_addr;
assign ctrl_bankmachine15_sink_sink_valid = ctrl_bankmachine15_source_valid;
assign ctrl_bankmachine15_source_ready = ctrl_bankmachine15_sink_sink_ready;
assign ctrl_bankmachine15_sink_sink_first = ctrl_bankmachine15_source_first;
assign ctrl_bankmachine15_sink_sink_last = ctrl_bankmachine15_source_last;
assign ctrl_bankmachine15_sink_sink_payload_we = ctrl_bankmachine15_source_payload_we;
assign ctrl_bankmachine15_sink_sink_payload_addr = ctrl_bankmachine15_source_payload_addr;
assign ctrl_bankmachine15_source_source_ready = (ctrl_bankmachine15_req_wdata_ready | ctrl_bankmachine15_req_rdata_valid);
assign ctrl_bankmachine15_req_lock = (ctrl_bankmachine15_source_valid | ctrl_bankmachine15_source_source_valid);
assign ctrl_bankmachine15_row_hit = (ctrl_bankmachine15_row == ctrl_bankmachine15_source_source_payload_addr[21:7]);
assign ctrl_bankmachine15_cmd_payload_ba = 4'd15;

// synthesis translate_off
reg dummy_d_61;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine15_cmd_payload_a <= 15'd0;
	if (ctrl_bankmachine15_row_col_n_addr_sel) begin
		ctrl_bankmachine15_cmd_payload_a <= ctrl_bankmachine15_source_source_payload_addr[21:7];
	end else begin
		ctrl_bankmachine15_cmd_payload_a <= ((ctrl_bankmachine15_auto_precharge <<< 4'd10) | {ctrl_bankmachine15_source_source_payload_addr[6:0], {3{1'd0}}});
	end
// synthesis translate_off
	dummy_d_61 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine15_twtpcon_valid = ((ctrl_bankmachine15_cmd_valid & ctrl_bankmachine15_cmd_ready) & ctrl_bankmachine15_cmd_payload_is_write);
assign ctrl_bankmachine15_trccon_valid = ((ctrl_bankmachine15_cmd_valid & ctrl_bankmachine15_cmd_ready) & ctrl_bankmachine15_row_open);
assign ctrl_bankmachine15_trascon_valid = ((ctrl_bankmachine15_cmd_valid & ctrl_bankmachine15_cmd_ready) & ctrl_bankmachine15_row_open);
assign ctrl_bankmachine15_trtpcon_valid = ((ctrl_bankmachine15_cmd_valid & ctrl_bankmachine15_cmd_ready) & ctrl_bankmachine15_cmd_payload_is_read);

// synthesis translate_off
reg dummy_d_62;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine15_auto_precharge <= 1'd0;
	if ((ctrl_bankmachine15_source_valid & ctrl_bankmachine15_source_source_valid)) begin
		if ((ctrl_bankmachine15_source_payload_addr[21:7] != ctrl_bankmachine15_source_source_payload_addr[21:7])) begin
			ctrl_bankmachine15_auto_precharge <= (ctrl_bankmachine15_row_close == 1'd0);
		end
	end
// synthesis translate_off
	dummy_d_62 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine15_syncfifo15_din = {ctrl_bankmachine15_fifo_in_last, ctrl_bankmachine15_fifo_in_first, ctrl_bankmachine15_fifo_in_payload_addr, ctrl_bankmachine15_fifo_in_payload_we};
assign {ctrl_bankmachine15_fifo_out_last, ctrl_bankmachine15_fifo_out_first, ctrl_bankmachine15_fifo_out_payload_addr, ctrl_bankmachine15_fifo_out_payload_we} = ctrl_bankmachine15_syncfifo15_dout;
assign ctrl_bankmachine15_sink_ready = ctrl_bankmachine15_syncfifo15_writable;
assign ctrl_bankmachine15_syncfifo15_we = ctrl_bankmachine15_sink_valid;
assign ctrl_bankmachine15_fifo_in_first = ctrl_bankmachine15_sink_first;
assign ctrl_bankmachine15_fifo_in_last = ctrl_bankmachine15_sink_last;
assign ctrl_bankmachine15_fifo_in_payload_we = ctrl_bankmachine15_sink_payload_we;
assign ctrl_bankmachine15_fifo_in_payload_addr = ctrl_bankmachine15_sink_payload_addr;
assign ctrl_bankmachine15_source_valid = ctrl_bankmachine15_syncfifo15_readable;
assign ctrl_bankmachine15_source_first = ctrl_bankmachine15_fifo_out_first;
assign ctrl_bankmachine15_source_last = ctrl_bankmachine15_fifo_out_last;
assign ctrl_bankmachine15_source_payload_we = ctrl_bankmachine15_fifo_out_payload_we;
assign ctrl_bankmachine15_source_payload_addr = ctrl_bankmachine15_fifo_out_payload_addr;
assign ctrl_bankmachine15_syncfifo15_re = ctrl_bankmachine15_source_ready;

// synthesis translate_off
reg dummy_d_63;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine15_wrport_adr <= 3'd0;
	if (ctrl_bankmachine15_replace) begin
		ctrl_bankmachine15_wrport_adr <= (ctrl_bankmachine15_produce - 1'd1);
	end else begin
		ctrl_bankmachine15_wrport_adr <= ctrl_bankmachine15_produce;
	end
// synthesis translate_off
	dummy_d_63 <= dummy_s;
// synthesis translate_on
end
assign ctrl_bankmachine15_wrport_dat_w = ctrl_bankmachine15_syncfifo15_din;
assign ctrl_bankmachine15_wrport_we = (ctrl_bankmachine15_syncfifo15_we & (ctrl_bankmachine15_syncfifo15_writable | ctrl_bankmachine15_replace));
assign ctrl_bankmachine15_do_read = (ctrl_bankmachine15_syncfifo15_readable & ctrl_bankmachine15_syncfifo15_re);
assign ctrl_bankmachine15_rdport_adr = ctrl_bankmachine15_consume;
assign ctrl_bankmachine15_syncfifo15_dout = ctrl_bankmachine15_rdport_dat_r;
assign ctrl_bankmachine15_syncfifo15_writable = (ctrl_bankmachine15_level != 4'd8);
assign ctrl_bankmachine15_syncfifo15_readable = (ctrl_bankmachine15_level != 1'd0);
assign ctrl_bankmachine15_pipe_valid_sink_ready = ((~ctrl_bankmachine15_pipe_valid_source_valid) | ctrl_bankmachine15_pipe_valid_source_ready);
assign ctrl_bankmachine15_pipe_valid_sink_valid = ctrl_bankmachine15_sink_sink_valid;
assign ctrl_bankmachine15_sink_sink_ready = ctrl_bankmachine15_pipe_valid_sink_ready;
assign ctrl_bankmachine15_pipe_valid_sink_first = ctrl_bankmachine15_sink_sink_first;
assign ctrl_bankmachine15_pipe_valid_sink_last = ctrl_bankmachine15_sink_sink_last;
assign ctrl_bankmachine15_pipe_valid_sink_payload_we = ctrl_bankmachine15_sink_sink_payload_we;
assign ctrl_bankmachine15_pipe_valid_sink_payload_addr = ctrl_bankmachine15_sink_sink_payload_addr;
assign ctrl_bankmachine15_source_source_valid = ctrl_bankmachine15_pipe_valid_source_valid;
assign ctrl_bankmachine15_pipe_valid_source_ready = ctrl_bankmachine15_source_source_ready;
assign ctrl_bankmachine15_source_source_first = ctrl_bankmachine15_pipe_valid_source_first;
assign ctrl_bankmachine15_source_source_last = ctrl_bankmachine15_pipe_valid_source_last;
assign ctrl_bankmachine15_source_source_payload_we = ctrl_bankmachine15_pipe_valid_source_payload_we;
assign ctrl_bankmachine15_source_source_payload_addr = ctrl_bankmachine15_pipe_valid_source_payload_addr;

// synthesis translate_off
reg dummy_d_64;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine15_req_wdata_ready <= 1'd0;
	ctrl_bankmachine15_req_rdata_valid <= 1'd0;
	ctrl_bankmachine15_refresh_gnt <= 1'd0;
	ctrl_bankmachine15_cmd_valid <= 1'd0;
	ctrl_bankmachine15_cmd_payload_cas <= 1'd0;
	ctrl_bankmachine15_cmd_payload_ras <= 1'd0;
	ctrl_bankmachine15_cmd_payload_we <= 1'd0;
	ctrl_bankmachine15_cmd_payload_is_cmd <= 1'd0;
	ctrl_bankmachine15_cmd_payload_is_read <= 1'd0;
	ctrl_bankmachine15_cmd_payload_is_write <= 1'd0;
	ctrl_bankmachine15_row_open <= 1'd0;
	ctrl_bankmachine15_row_close <= 1'd0;
	ctrl_bankmachine15_row_col_n_addr_sel <= 1'd0;
	bankmachine15_next_state <= 4'd0;
	bankmachine15_next_state <= bankmachine15_state;
	case (bankmachine15_state)
		1'd1: begin
			if (((ctrl_bankmachine15_twtpcon_ready & ctrl_bankmachine15_trtpcon_ready) & ctrl_bankmachine15_trascon_ready)) begin
				ctrl_bankmachine15_cmd_valid <= 1'd1;
				if (ctrl_bankmachine15_cmd_ready) begin
					bankmachine15_next_state <= 3'd5;
				end
				ctrl_bankmachine15_cmd_payload_ras <= 1'd1;
				ctrl_bankmachine15_cmd_payload_we <= 1'd1;
				ctrl_bankmachine15_cmd_payload_is_cmd <= 1'd1;
			end
			ctrl_bankmachine15_row_close <= 1'd1;
		end
		2'd2: begin
			if (((ctrl_bankmachine15_twtpcon_ready & ctrl_bankmachine15_trtpcon_ready) & ctrl_bankmachine15_trascon_ready)) begin
				bankmachine15_next_state <= 3'd5;
			end
			ctrl_bankmachine15_row_close <= 1'd1;
		end
		2'd3: begin
			if (ctrl_bankmachine15_trccon_ready) begin
				ctrl_bankmachine15_row_col_n_addr_sel <= 1'd1;
				ctrl_bankmachine15_row_open <= 1'd1;
				ctrl_bankmachine15_cmd_valid <= 1'd1;
				ctrl_bankmachine15_cmd_payload_is_cmd <= 1'd1;
				if (ctrl_bankmachine15_cmd_ready) begin
					bankmachine15_next_state <= 4'd8;
				end
				ctrl_bankmachine15_cmd_payload_ras <= 1'd1;
			end
		end
		3'd4: begin
			if (((ctrl_bankmachine15_twtpcon_ready & ctrl_bankmachine15_trtpcon_ready) & ctrl_bankmachine15_trascon_ready)) begin
				ctrl_bankmachine15_refresh_gnt <= 1'd1;
			end
			ctrl_bankmachine15_row_close <= 1'd1;
			ctrl_bankmachine15_cmd_payload_is_cmd <= 1'd1;
			if ((~ctrl_bankmachine15_refresh_req)) begin
				bankmachine15_next_state <= 1'd0;
			end
		end
		3'd5: begin
			bankmachine15_next_state <= 3'd6;
		end
		3'd6: begin
			bankmachine15_next_state <= 3'd7;
		end
		3'd7: begin
			bankmachine15_next_state <= 2'd3;
		end
		4'd8: begin
			bankmachine15_next_state <= 4'd9;
		end
		4'd9: begin
			bankmachine15_next_state <= 4'd10;
		end
		4'd10: begin
			bankmachine15_next_state <= 1'd0;
		end
		default: begin
			if (ctrl_bankmachine15_refresh_req) begin
				bankmachine15_next_state <= 3'd4;
			end else begin
				if (ctrl_bankmachine15_source_source_valid) begin
					if (ctrl_bankmachine15_row_opened) begin
						if (ctrl_bankmachine15_row_hit) begin
							ctrl_bankmachine15_cmd_valid <= 1'd1;
							if (ctrl_bankmachine15_source_source_payload_we) begin
								ctrl_bankmachine15_req_wdata_ready <= ctrl_bankmachine15_cmd_ready;
								ctrl_bankmachine15_cmd_payload_is_write <= 1'd1;
								ctrl_bankmachine15_cmd_payload_we <= 1'd1;
							end else begin
								ctrl_bankmachine15_req_rdata_valid <= ctrl_bankmachine15_cmd_ready;
								ctrl_bankmachine15_cmd_payload_is_read <= 1'd1;
							end
							ctrl_bankmachine15_cmd_payload_cas <= 1'd1;
							if ((ctrl_bankmachine15_cmd_ready & ctrl_bankmachine15_auto_precharge)) begin
								bankmachine15_next_state <= 2'd2;
							end
						end else begin
							bankmachine15_next_state <= 1'd1;
						end
					end else begin
						bankmachine15_next_state <= 2'd3;
					end
				end
			end
		end
	endcase
// synthesis translate_off
	dummy_d_64 <= dummy_s;
// synthesis translate_on
end
assign ctrl_trrdcon_valid = ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ((ctrl_choose_cmd_cmd_payload_ras & (~ctrl_choose_cmd_cmd_payload_cas)) & (~ctrl_choose_cmd_cmd_payload_we)));
assign ctrl_tfawcon_valid = ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ((ctrl_choose_cmd_cmd_payload_ras & (~ctrl_choose_cmd_cmd_payload_cas)) & (~ctrl_choose_cmd_cmd_payload_we)));
assign ctrl_ras_allowed = (ctrl_trrdcon_ready & ctrl_tfawcon_ready);
assign ctrl_tccdcon_valid = ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_cmd_payload_is_write | ctrl_choose_req_cmd_payload_is_read));
assign ctrl_cas_allowed = ctrl_tccdcon_ready;
assign ctrl_twtrcon_valid = ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_write);
assign ctrl_read_available = ((((((((((((((((ctrl_bankmachine0_cmd_valid & ctrl_bankmachine0_cmd_payload_is_read) | (ctrl_bankmachine1_cmd_valid & ctrl_bankmachine1_cmd_payload_is_read)) | (ctrl_bankmachine2_cmd_valid & ctrl_bankmachine2_cmd_payload_is_read)) | (ctrl_bankmachine3_cmd_valid & ctrl_bankmachine3_cmd_payload_is_read)) | (ctrl_bankmachine4_cmd_valid & ctrl_bankmachine4_cmd_payload_is_read)) | (ctrl_bankmachine5_cmd_valid & ctrl_bankmachine5_cmd_payload_is_read)) | (ctrl_bankmachine6_cmd_valid & ctrl_bankmachine6_cmd_payload_is_read)) | (ctrl_bankmachine7_cmd_valid & ctrl_bankmachine7_cmd_payload_is_read)) | (ctrl_bankmachine8_cmd_valid & ctrl_bankmachine8_cmd_payload_is_read)) | (ctrl_bankmachine9_cmd_valid & ctrl_bankmachine9_cmd_payload_is_read)) | (ctrl_bankmachine10_cmd_valid & ctrl_bankmachine10_cmd_payload_is_read)) | (ctrl_bankmachine11_cmd_valid & ctrl_bankmachine11_cmd_payload_is_read)) | (ctrl_bankmachine12_cmd_valid & ctrl_bankmachine12_cmd_payload_is_read)) | (ctrl_bankmachine13_cmd_valid & ctrl_bankmachine13_cmd_payload_is_read)) | (ctrl_bankmachine14_cmd_valid & ctrl_bankmachine14_cmd_payload_is_read)) | (ctrl_bankmachine15_cmd_valid & ctrl_bankmachine15_cmd_payload_is_read));
assign ctrl_write_available = ((((((((((((((((ctrl_bankmachine0_cmd_valid & ctrl_bankmachine0_cmd_payload_is_write) | (ctrl_bankmachine1_cmd_valid & ctrl_bankmachine1_cmd_payload_is_write)) | (ctrl_bankmachine2_cmd_valid & ctrl_bankmachine2_cmd_payload_is_write)) | (ctrl_bankmachine3_cmd_valid & ctrl_bankmachine3_cmd_payload_is_write)) | (ctrl_bankmachine4_cmd_valid & ctrl_bankmachine4_cmd_payload_is_write)) | (ctrl_bankmachine5_cmd_valid & ctrl_bankmachine5_cmd_payload_is_write)) | (ctrl_bankmachine6_cmd_valid & ctrl_bankmachine6_cmd_payload_is_write)) | (ctrl_bankmachine7_cmd_valid & ctrl_bankmachine7_cmd_payload_is_write)) | (ctrl_bankmachine8_cmd_valid & ctrl_bankmachine8_cmd_payload_is_write)) | (ctrl_bankmachine9_cmd_valid & ctrl_bankmachine9_cmd_payload_is_write)) | (ctrl_bankmachine10_cmd_valid & ctrl_bankmachine10_cmd_payload_is_write)) | (ctrl_bankmachine11_cmd_valid & ctrl_bankmachine11_cmd_payload_is_write)) | (ctrl_bankmachine12_cmd_valid & ctrl_bankmachine12_cmd_payload_is_write)) | (ctrl_bankmachine13_cmd_valid & ctrl_bankmachine13_cmd_payload_is_write)) | (ctrl_bankmachine14_cmd_valid & ctrl_bankmachine14_cmd_payload_is_write)) | (ctrl_bankmachine15_cmd_valid & ctrl_bankmachine15_cmd_payload_is_write));
assign ctrl_max_time0 = (ctrl_time0 == 1'd0);
assign ctrl_max_time1 = (ctrl_time1 == 1'd0);
assign ctrl_bankmachine0_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine1_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine2_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine3_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine4_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine5_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine6_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine7_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine8_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine9_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine10_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine11_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine12_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine13_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine14_refresh_req = ctrl_cmd_valid;
assign ctrl_bankmachine15_refresh_req = ctrl_cmd_valid;
assign ctrl_go_to_refresh = (((((((((((((((ctrl_bankmachine0_refresh_gnt & ctrl_bankmachine1_refresh_gnt) & ctrl_bankmachine2_refresh_gnt) & ctrl_bankmachine3_refresh_gnt) & ctrl_bankmachine4_refresh_gnt) & ctrl_bankmachine5_refresh_gnt) & ctrl_bankmachine6_refresh_gnt) & ctrl_bankmachine7_refresh_gnt) & ctrl_bankmachine8_refresh_gnt) & ctrl_bankmachine9_refresh_gnt) & ctrl_bankmachine10_refresh_gnt) & ctrl_bankmachine11_refresh_gnt) & ctrl_bankmachine12_refresh_gnt) & ctrl_bankmachine13_refresh_gnt) & ctrl_bankmachine14_refresh_gnt) & ctrl_bankmachine15_refresh_gnt);
assign ctrl_interface_rdata = {ctrl_dfi_p3_rddata, ctrl_dfi_p2_rddata, ctrl_dfi_p1_rddata, ctrl_dfi_p0_rddata};
assign {ctrl_dfi_p3_wrdata, ctrl_dfi_p2_wrdata, ctrl_dfi_p1_wrdata, ctrl_dfi_p0_wrdata} = ctrl_interface_wdata;
assign {ctrl_dfi_p3_wrdata_mask, ctrl_dfi_p2_wrdata_mask, ctrl_dfi_p1_wrdata_mask, ctrl_dfi_p0_wrdata_mask} = (~ctrl_interface_wdata_we);

// synthesis translate_off
reg dummy_d_65;
// synthesis translate_on
always @(*) begin
	ctrl_choose_cmd_requests <= 16'd0;
	ctrl_choose_cmd_requests[0] <= (ctrl_bankmachine0_cmd_valid & ((((ctrl_bankmachine0_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine0_cmd_payload_ras & (~ctrl_bankmachine0_cmd_payload_cas)) & (~ctrl_bankmachine0_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine0_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine0_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[1] <= (ctrl_bankmachine1_cmd_valid & ((((ctrl_bankmachine1_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine1_cmd_payload_ras & (~ctrl_bankmachine1_cmd_payload_cas)) & (~ctrl_bankmachine1_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine1_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine1_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[2] <= (ctrl_bankmachine2_cmd_valid & ((((ctrl_bankmachine2_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine2_cmd_payload_ras & (~ctrl_bankmachine2_cmd_payload_cas)) & (~ctrl_bankmachine2_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine2_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine2_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[3] <= (ctrl_bankmachine3_cmd_valid & ((((ctrl_bankmachine3_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine3_cmd_payload_ras & (~ctrl_bankmachine3_cmd_payload_cas)) & (~ctrl_bankmachine3_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine3_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine3_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[4] <= (ctrl_bankmachine4_cmd_valid & ((((ctrl_bankmachine4_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine4_cmd_payload_ras & (~ctrl_bankmachine4_cmd_payload_cas)) & (~ctrl_bankmachine4_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine4_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine4_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[5] <= (ctrl_bankmachine5_cmd_valid & ((((ctrl_bankmachine5_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine5_cmd_payload_ras & (~ctrl_bankmachine5_cmd_payload_cas)) & (~ctrl_bankmachine5_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine5_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine5_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[6] <= (ctrl_bankmachine6_cmd_valid & ((((ctrl_bankmachine6_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine6_cmd_payload_ras & (~ctrl_bankmachine6_cmd_payload_cas)) & (~ctrl_bankmachine6_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine6_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine6_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[7] <= (ctrl_bankmachine7_cmd_valid & ((((ctrl_bankmachine7_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine7_cmd_payload_ras & (~ctrl_bankmachine7_cmd_payload_cas)) & (~ctrl_bankmachine7_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine7_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine7_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[8] <= (ctrl_bankmachine8_cmd_valid & ((((ctrl_bankmachine8_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine8_cmd_payload_ras & (~ctrl_bankmachine8_cmd_payload_cas)) & (~ctrl_bankmachine8_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine8_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine8_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[9] <= (ctrl_bankmachine9_cmd_valid & ((((ctrl_bankmachine9_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine9_cmd_payload_ras & (~ctrl_bankmachine9_cmd_payload_cas)) & (~ctrl_bankmachine9_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine9_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine9_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[10] <= (ctrl_bankmachine10_cmd_valid & ((((ctrl_bankmachine10_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine10_cmd_payload_ras & (~ctrl_bankmachine10_cmd_payload_cas)) & (~ctrl_bankmachine10_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine10_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine10_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[11] <= (ctrl_bankmachine11_cmd_valid & ((((ctrl_bankmachine11_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine11_cmd_payload_ras & (~ctrl_bankmachine11_cmd_payload_cas)) & (~ctrl_bankmachine11_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine11_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine11_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[12] <= (ctrl_bankmachine12_cmd_valid & ((((ctrl_bankmachine12_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine12_cmd_payload_ras & (~ctrl_bankmachine12_cmd_payload_cas)) & (~ctrl_bankmachine12_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine12_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine12_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[13] <= (ctrl_bankmachine13_cmd_valid & ((((ctrl_bankmachine13_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine13_cmd_payload_ras & (~ctrl_bankmachine13_cmd_payload_cas)) & (~ctrl_bankmachine13_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine13_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine13_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[14] <= (ctrl_bankmachine14_cmd_valid & ((((ctrl_bankmachine14_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine14_cmd_payload_ras & (~ctrl_bankmachine14_cmd_payload_cas)) & (~ctrl_bankmachine14_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine14_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine14_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
	ctrl_choose_cmd_requests[15] <= (ctrl_bankmachine15_cmd_valid & ((((ctrl_bankmachine15_cmd_payload_is_cmd & ctrl_choose_cmd_want_cmds) & ((~((ctrl_bankmachine15_cmd_payload_ras & (~ctrl_bankmachine15_cmd_payload_cas)) & (~ctrl_bankmachine15_cmd_payload_we))) | ctrl_choose_cmd_want_activates)) | (ctrl_bankmachine15_cmd_payload_is_read & ctrl_choose_cmd_want_reads)) | (ctrl_bankmachine15_cmd_payload_is_write & ctrl_choose_cmd_want_writes)));
// synthesis translate_off
	dummy_d_65 <= dummy_s;
// synthesis translate_on
end
assign ctrl_choose_cmd_request = ctrl_choose_cmd_requests;
assign ctrl_choose_cmd_cmd_valid = rhs_self0;
assign ctrl_choose_cmd_cmd_payload_a = rhs_self1;
assign ctrl_choose_cmd_cmd_payload_ba = rhs_self2;
assign ctrl_choose_cmd_cmd_payload_is_read = rhs_self3;
assign ctrl_choose_cmd_cmd_payload_is_write = rhs_self4;
assign ctrl_choose_cmd_cmd_payload_is_cmd = rhs_self5;

// synthesis translate_off
reg dummy_d_66;
// synthesis translate_on
always @(*) begin
	ctrl_choose_cmd_cmd_payload_cas <= 1'd0;
	if (ctrl_choose_cmd_cmd_valid) begin
		ctrl_choose_cmd_cmd_payload_cas <= t_self0;
	end
// synthesis translate_off
	dummy_d_66 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_67;
// synthesis translate_on
always @(*) begin
	ctrl_choose_cmd_cmd_payload_ras <= 1'd0;
	if (ctrl_choose_cmd_cmd_valid) begin
		ctrl_choose_cmd_cmd_payload_ras <= t_self1;
	end
// synthesis translate_off
	dummy_d_67 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_68;
// synthesis translate_on
always @(*) begin
	ctrl_choose_cmd_cmd_payload_we <= 1'd0;
	if (ctrl_choose_cmd_cmd_valid) begin
		ctrl_choose_cmd_cmd_payload_we <= t_self2;
	end
// synthesis translate_off
	dummy_d_68 <= dummy_s;
// synthesis translate_on
end
assign ctrl_choose_cmd_ce = (ctrl_choose_cmd_cmd_ready | (~ctrl_choose_cmd_cmd_valid));

// synthesis translate_off
reg dummy_d_69;
// synthesis translate_on
always @(*) begin
	ctrl_choose_req_requests <= 16'd0;
	ctrl_choose_req_requests[0] <= (ctrl_bankmachine0_cmd_valid & ((((ctrl_bankmachine0_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine0_cmd_payload_ras & (~ctrl_bankmachine0_cmd_payload_cas)) & (~ctrl_bankmachine0_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine0_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine0_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[1] <= (ctrl_bankmachine1_cmd_valid & ((((ctrl_bankmachine1_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine1_cmd_payload_ras & (~ctrl_bankmachine1_cmd_payload_cas)) & (~ctrl_bankmachine1_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine1_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine1_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[2] <= (ctrl_bankmachine2_cmd_valid & ((((ctrl_bankmachine2_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine2_cmd_payload_ras & (~ctrl_bankmachine2_cmd_payload_cas)) & (~ctrl_bankmachine2_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine2_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine2_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[3] <= (ctrl_bankmachine3_cmd_valid & ((((ctrl_bankmachine3_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine3_cmd_payload_ras & (~ctrl_bankmachine3_cmd_payload_cas)) & (~ctrl_bankmachine3_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine3_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine3_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[4] <= (ctrl_bankmachine4_cmd_valid & ((((ctrl_bankmachine4_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine4_cmd_payload_ras & (~ctrl_bankmachine4_cmd_payload_cas)) & (~ctrl_bankmachine4_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine4_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine4_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[5] <= (ctrl_bankmachine5_cmd_valid & ((((ctrl_bankmachine5_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine5_cmd_payload_ras & (~ctrl_bankmachine5_cmd_payload_cas)) & (~ctrl_bankmachine5_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine5_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine5_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[6] <= (ctrl_bankmachine6_cmd_valid & ((((ctrl_bankmachine6_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine6_cmd_payload_ras & (~ctrl_bankmachine6_cmd_payload_cas)) & (~ctrl_bankmachine6_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine6_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine6_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[7] <= (ctrl_bankmachine7_cmd_valid & ((((ctrl_bankmachine7_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine7_cmd_payload_ras & (~ctrl_bankmachine7_cmd_payload_cas)) & (~ctrl_bankmachine7_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine7_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine7_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[8] <= (ctrl_bankmachine8_cmd_valid & ((((ctrl_bankmachine8_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine8_cmd_payload_ras & (~ctrl_bankmachine8_cmd_payload_cas)) & (~ctrl_bankmachine8_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine8_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine8_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[9] <= (ctrl_bankmachine9_cmd_valid & ((((ctrl_bankmachine9_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine9_cmd_payload_ras & (~ctrl_bankmachine9_cmd_payload_cas)) & (~ctrl_bankmachine9_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine9_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine9_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[10] <= (ctrl_bankmachine10_cmd_valid & ((((ctrl_bankmachine10_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine10_cmd_payload_ras & (~ctrl_bankmachine10_cmd_payload_cas)) & (~ctrl_bankmachine10_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine10_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine10_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[11] <= (ctrl_bankmachine11_cmd_valid & ((((ctrl_bankmachine11_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine11_cmd_payload_ras & (~ctrl_bankmachine11_cmd_payload_cas)) & (~ctrl_bankmachine11_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine11_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine11_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[12] <= (ctrl_bankmachine12_cmd_valid & ((((ctrl_bankmachine12_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine12_cmd_payload_ras & (~ctrl_bankmachine12_cmd_payload_cas)) & (~ctrl_bankmachine12_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine12_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine12_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[13] <= (ctrl_bankmachine13_cmd_valid & ((((ctrl_bankmachine13_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine13_cmd_payload_ras & (~ctrl_bankmachine13_cmd_payload_cas)) & (~ctrl_bankmachine13_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine13_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine13_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[14] <= (ctrl_bankmachine14_cmd_valid & ((((ctrl_bankmachine14_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine14_cmd_payload_ras & (~ctrl_bankmachine14_cmd_payload_cas)) & (~ctrl_bankmachine14_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine14_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine14_cmd_payload_is_write & ctrl_choose_req_want_writes)));
	ctrl_choose_req_requests[15] <= (ctrl_bankmachine15_cmd_valid & ((((ctrl_bankmachine15_cmd_payload_is_cmd & ctrl_choose_req_want_cmds) & ((~((ctrl_bankmachine15_cmd_payload_ras & (~ctrl_bankmachine15_cmd_payload_cas)) & (~ctrl_bankmachine15_cmd_payload_we))) | ctrl_choose_req_want_activates)) | (ctrl_bankmachine15_cmd_payload_is_read & ctrl_choose_req_want_reads)) | (ctrl_bankmachine15_cmd_payload_is_write & ctrl_choose_req_want_writes)));
// synthesis translate_off
	dummy_d_69 <= dummy_s;
// synthesis translate_on
end
assign ctrl_choose_req_request = ctrl_choose_req_requests;
assign ctrl_choose_req_cmd_valid = rhs_self6;
assign ctrl_choose_req_cmd_payload_a = rhs_self7;
assign ctrl_choose_req_cmd_payload_ba = rhs_self8;
assign ctrl_choose_req_cmd_payload_is_read = rhs_self9;
assign ctrl_choose_req_cmd_payload_is_write = rhs_self10;
assign ctrl_choose_req_cmd_payload_is_cmd = rhs_self11;

// synthesis translate_off
reg dummy_d_70;
// synthesis translate_on
always @(*) begin
	ctrl_choose_req_cmd_payload_cas <= 1'd0;
	if (ctrl_choose_req_cmd_valid) begin
		ctrl_choose_req_cmd_payload_cas <= t_self3;
	end
// synthesis translate_off
	dummy_d_70 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_71;
// synthesis translate_on
always @(*) begin
	ctrl_choose_req_cmd_payload_ras <= 1'd0;
	if (ctrl_choose_req_cmd_valid) begin
		ctrl_choose_req_cmd_payload_ras <= t_self4;
	end
// synthesis translate_off
	dummy_d_71 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_72;
// synthesis translate_on
always @(*) begin
	ctrl_choose_req_cmd_payload_we <= 1'd0;
	if (ctrl_choose_req_cmd_valid) begin
		ctrl_choose_req_cmd_payload_we <= t_self5;
	end
// synthesis translate_off
	dummy_d_72 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_73;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine0_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 1'd0))) begin
		ctrl_bankmachine0_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 1'd0))) begin
		ctrl_bankmachine0_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_73 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_74;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine1_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 1'd1))) begin
		ctrl_bankmachine1_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 1'd1))) begin
		ctrl_bankmachine1_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_74 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_75;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine2_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 2'd2))) begin
		ctrl_bankmachine2_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 2'd2))) begin
		ctrl_bankmachine2_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_75 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_76;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine3_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 2'd3))) begin
		ctrl_bankmachine3_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 2'd3))) begin
		ctrl_bankmachine3_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_76 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_77;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine4_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 3'd4))) begin
		ctrl_bankmachine4_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 3'd4))) begin
		ctrl_bankmachine4_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_77 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_78;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine5_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 3'd5))) begin
		ctrl_bankmachine5_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 3'd5))) begin
		ctrl_bankmachine5_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_78 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_79;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine6_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 3'd6))) begin
		ctrl_bankmachine6_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 3'd6))) begin
		ctrl_bankmachine6_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_79 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_80;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine7_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 3'd7))) begin
		ctrl_bankmachine7_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 3'd7))) begin
		ctrl_bankmachine7_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_80 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_81;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine8_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd8))) begin
		ctrl_bankmachine8_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd8))) begin
		ctrl_bankmachine8_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_81 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_82;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine9_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd9))) begin
		ctrl_bankmachine9_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd9))) begin
		ctrl_bankmachine9_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_82 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_83;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine10_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd10))) begin
		ctrl_bankmachine10_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd10))) begin
		ctrl_bankmachine10_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_83 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_84;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine11_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd11))) begin
		ctrl_bankmachine11_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd11))) begin
		ctrl_bankmachine11_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_84 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_85;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine12_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd12))) begin
		ctrl_bankmachine12_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd12))) begin
		ctrl_bankmachine12_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_85 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_86;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine13_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd13))) begin
		ctrl_bankmachine13_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd13))) begin
		ctrl_bankmachine13_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_86 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_87;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine14_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd14))) begin
		ctrl_bankmachine14_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd14))) begin
		ctrl_bankmachine14_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_87 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_88;
// synthesis translate_on
always @(*) begin
	ctrl_bankmachine15_cmd_ready <= 1'd0;
	if (((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & (ctrl_choose_cmd_grant == 4'd15))) begin
		ctrl_bankmachine15_cmd_ready <= 1'd1;
	end
	if (((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & (ctrl_choose_req_grant == 4'd15))) begin
		ctrl_bankmachine15_cmd_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_88 <= dummy_s;
// synthesis translate_on
end
assign ctrl_choose_req_ce = (ctrl_choose_req_cmd_ready | (~ctrl_choose_req_cmd_valid));
assign ctrl_dfi_p0_reset_n = 1'd1;
assign ctrl_dfi_p0_cke = {1{ctrl_steerer0}};
assign ctrl_dfi_p0_odt = {1{ctrl_steerer1}};
assign ctrl_dfi_p0_bank = ctrl_steerer_bank0;
assign ctrl_dfi_p0_address = ctrl_steerer_address0;
assign ctrl_dfi_p1_reset_n = 1'd1;
assign ctrl_dfi_p1_cke = {1{ctrl_steerer2}};
assign ctrl_dfi_p1_odt = {1{ctrl_steerer3}};
assign ctrl_dfi_p1_bank = ctrl_steerer_bank1;
assign ctrl_dfi_p1_address = ctrl_steerer_address1;
assign ctrl_dfi_p2_reset_n = 1'd1;
assign ctrl_dfi_p2_cke = {1{ctrl_steerer4}};
assign ctrl_dfi_p2_odt = {1{ctrl_steerer5}};
assign ctrl_dfi_p2_bank = ctrl_steerer_bank2;
assign ctrl_dfi_p2_address = ctrl_steerer_address2;
assign ctrl_dfi_p3_reset_n = 1'd1;
assign ctrl_dfi_p3_cke = {1{ctrl_steerer6}};
assign ctrl_dfi_p3_odt = {1{ctrl_steerer7}};
assign ctrl_dfi_p3_bank = ctrl_steerer_bank3;
assign ctrl_dfi_p3_address = ctrl_steerer_address3;
assign ctrl_tfawcon_count = ((((ctrl_tfawcon_self[0] + ctrl_tfawcon_self[1]) + ctrl_tfawcon_self[2]) + ctrl_tfawcon_self[3]) + ctrl_tfawcon_valid);

// synthesis translate_off
reg dummy_d_89;
// synthesis translate_on
always @(*) begin
	ctrl_cmd_ready <= 1'd0;
	ctrl_choose_cmd_want_cmds <= 1'd0;
	ctrl_choose_cmd_want_activates <= 1'd0;
	ctrl_choose_cmd_cmd_ready <= 1'd0;
	ctrl_choose_req_want_reads <= 1'd0;
	ctrl_choose_req_want_writes <= 1'd0;
	ctrl_choose_req_cmd_ready <= 1'd0;
	ctrl_steerer_sel0 <= 2'd0;
	ctrl_steerer_sel1 <= 2'd0;
	ctrl_steerer_sel2 <= 2'd0;
	ctrl_steerer_sel3 <= 2'd0;
	ctrl_en0 <= 1'd0;
	ctrl_en1 <= 1'd0;
	multiplexer_next_state <= 3'd0;
	multiplexer_next_state <= multiplexer_state;
	case (multiplexer_state)
		1'd1: begin
			ctrl_en1 <= 1'd1;
			ctrl_choose_req_want_writes <= 1'd1;
			if (1'd0) begin
				ctrl_choose_req_cmd_ready <= ((ctrl_cas_allowed | ctrl_stream_slot) & ((~((ctrl_choose_req_cmd_payload_ras & (~ctrl_choose_req_cmd_payload_cas)) & (~ctrl_choose_req_cmd_payload_we))) | ctrl_ras_allowed));
			end else begin
				ctrl_choose_cmd_want_cmds <= 1'd1;
				ctrl_choose_cmd_want_activates <= ctrl_ras_allowed;
				ctrl_choose_cmd_cmd_ready <= ((~((ctrl_choose_cmd_cmd_payload_ras & (~ctrl_choose_cmd_cmd_payload_cas)) & (~ctrl_choose_cmd_cmd_payload_we))) | ctrl_ras_allowed);
				ctrl_choose_req_cmd_ready <= ctrl_cas_allowed;
			end
			ctrl_steerer_sel0 <= 1'd0;
			if (1'd0) begin
				ctrl_steerer_sel0 <= 2'd2;
			end
			if (1'd0) begin
				ctrl_steerer_sel0 <= 1'd1;
			end
			ctrl_steerer_sel1 <= 1'd0;
			if (1'd0) begin
				ctrl_steerer_sel1 <= 2'd2;
			end
			if (1'd0) begin
				ctrl_steerer_sel1 <= 1'd1;
			end
			ctrl_steerer_sel2 <= 1'd0;
			if (1'd0) begin
				ctrl_steerer_sel2 <= 2'd2;
			end
			if (1'd1) begin
				ctrl_steerer_sel2 <= 1'd1;
			end
			ctrl_steerer_sel3 <= 1'd0;
			if (1'd1) begin
				ctrl_steerer_sel3 <= 2'd2;
			end
			if (1'd0) begin
				ctrl_steerer_sel3 <= 1'd1;
			end
			if (ctrl_read_available) begin
				if (((~ctrl_write_available) | ctrl_max_time1)) begin
					multiplexer_next_state <= 2'd3;
				end
			end
			if (ctrl_go_to_refresh) begin
				multiplexer_next_state <= 2'd2;
			end
		end
		2'd2: begin
			ctrl_steerer_sel0 <= 2'd3;
			ctrl_cmd_ready <= 1'd1;
			if (ctrl_cmd_last) begin
				if ((ctrl_write_available & (~ctrl_read_available))) begin
					multiplexer_next_state <= 1'd1;
				end else begin
					multiplexer_next_state <= 1'd0;
				end
			end
		end
		2'd3: begin
			if (ctrl_twtrcon_ready) begin
				multiplexer_next_state <= 1'd0;
			end
		end
		3'd4: begin
			multiplexer_next_state <= 3'd5;
		end
		3'd5: begin
			multiplexer_next_state <= 3'd6;
		end
		3'd6: begin
			multiplexer_next_state <= 1'd1;
		end
		default: begin
			ctrl_en0 <= 1'd1;
			ctrl_choose_req_want_reads <= 1'd1;
			if (1'd0) begin
				ctrl_choose_req_cmd_ready <= ((ctrl_cas_allowed | ctrl_stream_slot) & ((~((ctrl_choose_req_cmd_payload_ras & (~ctrl_choose_req_cmd_payload_cas)) & (~ctrl_choose_req_cmd_payload_we))) | ctrl_ras_allowed));
			end else begin
				ctrl_choose_cmd_want_cmds <= 1'd1;
				ctrl_choose_cmd_want_activates <= ctrl_ras_allowed;
				ctrl_choose_cmd_cmd_ready <= ((~((ctrl_choose_cmd_cmd_payload_ras & (~ctrl_choose_cmd_cmd_payload_cas)) & (~ctrl_choose_cmd_cmd_payload_we))) | ctrl_ras_allowed);
				ctrl_choose_req_cmd_ready <= ctrl_cas_allowed;
			end
			ctrl_steerer_sel0 <= 1'd0;
			if (1'd0) begin
				ctrl_steerer_sel0 <= 2'd2;
			end
			if (1'd1) begin
				ctrl_steerer_sel0 <= 1'd1;
			end
			ctrl_steerer_sel1 <= 1'd0;
			if (1'd1) begin
				ctrl_steerer_sel1 <= 2'd2;
			end
			if (1'd0) begin
				ctrl_steerer_sel1 <= 1'd1;
			end
			ctrl_steerer_sel2 <= 1'd0;
			if (1'd0) begin
				ctrl_steerer_sel2 <= 2'd2;
			end
			if (1'd0) begin
				ctrl_steerer_sel2 <= 1'd1;
			end
			ctrl_steerer_sel3 <= 1'd0;
			if (1'd0) begin
				ctrl_steerer_sel3 <= 2'd2;
			end
			if (1'd0) begin
				ctrl_steerer_sel3 <= 1'd1;
			end
			if (ctrl_write_available) begin
				if (((~ctrl_read_available) | ctrl_max_time0)) begin
					multiplexer_next_state <= 3'd4;
				end
			end
			if (ctrl_go_to_refresh) begin
				multiplexer_next_state <= 2'd2;
			end
		end
	endcase
// synthesis translate_off
	dummy_d_89 <= dummy_s;
// synthesis translate_on
end
assign roundrobin0_request = {(((p_cmd_payload_addr[10:7] == 1'd0) & (~(((((((((((((((locked0 | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin0_ce = ((~ctrl_interface_bank0_valid) & (~ctrl_interface_bank0_lock));
assign ctrl_interface_bank0_addr = rhs_self12;
assign ctrl_interface_bank0_we = rhs_self13;
assign ctrl_interface_bank0_valid = rhs_self14;
assign roundrobin1_request = {(((p_cmd_payload_addr[10:7] == 1'd1) & (~(((((((((((((((locked1 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin1_ce = ((~ctrl_interface_bank1_valid) & (~ctrl_interface_bank1_lock));
assign ctrl_interface_bank1_addr = rhs_self15;
assign ctrl_interface_bank1_we = rhs_self16;
assign ctrl_interface_bank1_valid = rhs_self17;
assign roundrobin2_request = {(((p_cmd_payload_addr[10:7] == 2'd2) & (~(((((((((((((((locked2 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin2_ce = ((~ctrl_interface_bank2_valid) & (~ctrl_interface_bank2_lock));
assign ctrl_interface_bank2_addr = rhs_self18;
assign ctrl_interface_bank2_we = rhs_self19;
assign ctrl_interface_bank2_valid = rhs_self20;
assign roundrobin3_request = {(((p_cmd_payload_addr[10:7] == 2'd3) & (~(((((((((((((((locked3 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin3_ce = ((~ctrl_interface_bank3_valid) & (~ctrl_interface_bank3_lock));
assign ctrl_interface_bank3_addr = rhs_self21;
assign ctrl_interface_bank3_we = rhs_self22;
assign ctrl_interface_bank3_valid = rhs_self23;
assign roundrobin4_request = {(((p_cmd_payload_addr[10:7] == 3'd4) & (~(((((((((((((((locked4 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin4_ce = ((~ctrl_interface_bank4_valid) & (~ctrl_interface_bank4_lock));
assign ctrl_interface_bank4_addr = rhs_self24;
assign ctrl_interface_bank4_we = rhs_self25;
assign ctrl_interface_bank4_valid = rhs_self26;
assign roundrobin5_request = {(((p_cmd_payload_addr[10:7] == 3'd5) & (~(((((((((((((((locked5 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin5_ce = ((~ctrl_interface_bank5_valid) & (~ctrl_interface_bank5_lock));
assign ctrl_interface_bank5_addr = rhs_self27;
assign ctrl_interface_bank5_we = rhs_self28;
assign ctrl_interface_bank5_valid = rhs_self29;
assign roundrobin6_request = {(((p_cmd_payload_addr[10:7] == 3'd6) & (~(((((((((((((((locked6 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin6_ce = ((~ctrl_interface_bank6_valid) & (~ctrl_interface_bank6_lock));
assign ctrl_interface_bank6_addr = rhs_self30;
assign ctrl_interface_bank6_we = rhs_self31;
assign ctrl_interface_bank6_valid = rhs_self32;
assign roundrobin7_request = {(((p_cmd_payload_addr[10:7] == 3'd7) & (~(((((((((((((((locked7 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin7_ce = ((~ctrl_interface_bank7_valid) & (~ctrl_interface_bank7_lock));
assign ctrl_interface_bank7_addr = rhs_self33;
assign ctrl_interface_bank7_we = rhs_self34;
assign ctrl_interface_bank7_valid = rhs_self35;
assign roundrobin8_request = {(((p_cmd_payload_addr[10:7] == 4'd8) & (~(((((((((((((((locked8 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin8_ce = ((~ctrl_interface_bank8_valid) & (~ctrl_interface_bank8_lock));
assign ctrl_interface_bank8_addr = rhs_self36;
assign ctrl_interface_bank8_we = rhs_self37;
assign ctrl_interface_bank8_valid = rhs_self38;
assign roundrobin9_request = {(((p_cmd_payload_addr[10:7] == 4'd9) & (~(((((((((((((((locked9 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin9_ce = ((~ctrl_interface_bank9_valid) & (~ctrl_interface_bank9_lock));
assign ctrl_interface_bank9_addr = rhs_self39;
assign ctrl_interface_bank9_we = rhs_self40;
assign ctrl_interface_bank9_valid = rhs_self41;
assign roundrobin10_request = {(((p_cmd_payload_addr[10:7] == 4'd10) & (~(((((((((((((((locked10 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin10_ce = ((~ctrl_interface_bank10_valid) & (~ctrl_interface_bank10_lock));
assign ctrl_interface_bank10_addr = rhs_self42;
assign ctrl_interface_bank10_we = rhs_self43;
assign ctrl_interface_bank10_valid = rhs_self44;
assign roundrobin11_request = {(((p_cmd_payload_addr[10:7] == 4'd11) & (~(((((((((((((((locked11 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin11_ce = ((~ctrl_interface_bank11_valid) & (~ctrl_interface_bank11_lock));
assign ctrl_interface_bank11_addr = rhs_self45;
assign ctrl_interface_bank11_we = rhs_self46;
assign ctrl_interface_bank11_valid = rhs_self47;
assign roundrobin12_request = {(((p_cmd_payload_addr[10:7] == 4'd12) & (~(((((((((((((((locked12 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin12_ce = ((~ctrl_interface_bank12_valid) & (~ctrl_interface_bank12_lock));
assign ctrl_interface_bank12_addr = rhs_self48;
assign ctrl_interface_bank12_we = rhs_self49;
assign ctrl_interface_bank12_valid = rhs_self50;
assign roundrobin13_request = {(((p_cmd_payload_addr[10:7] == 4'd13) & (~(((((((((((((((locked13 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin13_ce = ((~ctrl_interface_bank13_valid) & (~ctrl_interface_bank13_lock));
assign ctrl_interface_bank13_addr = rhs_self51;
assign ctrl_interface_bank13_we = rhs_self52;
assign ctrl_interface_bank13_valid = rhs_self53;
assign roundrobin14_request = {(((p_cmd_payload_addr[10:7] == 4'd14) & (~(((((((((((((((locked14 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin14_ce = ((~ctrl_interface_bank14_valid) & (~ctrl_interface_bank14_lock));
assign ctrl_interface_bank14_addr = rhs_self54;
assign ctrl_interface_bank14_we = rhs_self55;
assign ctrl_interface_bank14_valid = rhs_self56;
assign roundrobin15_request = {(((p_cmd_payload_addr[10:7] == 4'd15) & (~(((((((((((((((locked15 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))))) & p_cmd_valid)};
assign roundrobin15_ce = ((~ctrl_interface_bank15_valid) & (~ctrl_interface_bank15_lock));
assign ctrl_interface_bank15_addr = rhs_self57;
assign ctrl_interface_bank15_we = rhs_self58;
assign ctrl_interface_bank15_valid = rhs_self59;
assign p_cmd_ready = ((((((((((((((((1'd0 | (((roundrobin0_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 1'd0) & (~(((((((((((((((locked0 | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank0_ready)) | (((roundrobin1_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 1'd1) & (~(((((((((((((((locked1 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank1_ready)) | (((roundrobin2_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 2'd2) & (~(((((((((((((((locked2 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank2_ready)) | (((roundrobin3_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 2'd3) & (~(((((((((((((((locked3 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank3_ready)) | (((roundrobin4_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 3'd4) & (~(((((((((((((((locked4 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank4_ready)) | (((roundrobin5_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 3'd5) & (~(((((((((((((((locked5 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank5_ready)) | (((roundrobin6_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 3'd6) & (~(((((((((((((((locked6 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank6_ready)) | (((roundrobin7_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 3'd7) & (~(((((((((((((((locked7 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank7_ready)) | (((roundrobin8_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd8) & (~(((((((((((((((locked8 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank8_ready)) | (((roundrobin9_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd9) & (~(((((((((((((((locked9 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank9_ready)) | (((roundrobin10_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd10) & (~(((((((((((((((locked10 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank10_ready)) | (((roundrobin11_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd11) & (~(((((((((((((((locked11 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank11_ready)) | (((roundrobin12_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd12) & (~(((((((((((((((locked12 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank12_ready)) | (((roundrobin13_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd13) & (~(((((((((((((((locked13 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank13_ready)) | (((roundrobin14_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd14) & (~(((((((((((((((locked14 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0)))))) & ctrl_interface_bank14_ready)) | (((roundrobin15_grant == 1'd0) & ((p_cmd_payload_addr[10:7] == 4'd15) & (~(((((((((((((((locked15 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0)))))) & ctrl_interface_bank15_ready));
assign p_wdata_ready = new_master_wdata_ready2;
assign p_rdata_valid = new_master_rdata_valid8;
assign ctrl_interface_wdata = p_wdata_payload_data;
assign ctrl_interface_wdata_we = p_wdata_payload_we;
assign p_rdata_payload_data = ctrl_interface_rdata;
assign roundrobin0_grant = 1'd0;
assign roundrobin1_grant = 1'd0;
assign roundrobin2_grant = 1'd0;
assign roundrobin3_grant = 1'd0;
assign roundrobin4_grant = 1'd0;
assign roundrobin5_grant = 1'd0;
assign roundrobin6_grant = 1'd0;
assign roundrobin7_grant = 1'd0;
assign roundrobin8_grant = 1'd0;
assign roundrobin9_grant = 1'd0;
assign roundrobin10_grant = 1'd0;
assign roundrobin11_grant = 1'd0;
assign roundrobin12_grant = 1'd0;
assign roundrobin13_grant = 1'd0;
assign roundrobin14_grant = 1'd0;
assign roundrobin15_grant = 1'd0;
assign ce = ((~n_cmd_valid) | (n_cmd_ready & n_cmd_last));
assign write_cmd_grant = (grant == 1'd0);

// synthesis translate_off
reg dummy_d_90;
// synthesis translate_on
always @(*) begin
	request <= 2'd0;
	request[0] <= write_cmd_request;
	request[1] <= read_cmd_request;
// synthesis translate_off
	dummy_d_90 <= dummy_s;
// synthesis translate_on
end
assign read_cmd_grant = (grant == 1'd1);
assign write_sink_sink_valid = awvalid;
assign awready = write_sink_sink_ready;
assign write_sink_sink_first = aw_first;
assign write_sink_sink_last = aw_last;
assign write_sink_sink_payload_addr = awaddr;
assign write_sink_sink_payload_burst = awburst;
assign write_sink_sink_payload_len = awlen;
assign write_sink_sink_payload_size = awsize;
assign write_sink_sink_payload_lock = aw_payload_lock;
assign write_sink_sink_payload_prot = aw_payload_prot;
assign write_sink_sink_payload_cache = aw_payload_cache;
assign write_sink_sink_payload_qos = aw_payload_qos;
assign write_sink_sink_payload_region = aw_payload_region;
assign write_sink_sink_param_id = awid;
assign write_sink_sink_param_dest = aw_param_dest;
assign write_sink_sink_param_user = aw_param_user;
assign write_id_buffer_sink_valid = ((write_aw_valid & write_aw_first) & write_aw_ready);
assign write_id_buffer_sink_payload_id = write_aw_param_id;

// synthesis translate_off
reg dummy_d_91;
// synthesis translate_on
always @(*) begin
	write_id_buffer_source_ready <= 1'd0;
	write_resp_buffer_sink_valid <= 1'd0;
	write_resp_buffer_sink_payload_id <= 20'd0;
	write_resp_buffer_sink_payload_resp <= 2'd0;
	if (((write_w_buffer_source_valid & write_w_buffer_source_last) & write_w_buffer_source_ready)) begin
		write_resp_buffer_sink_valid <= 1'd1;
		write_resp_buffer_sink_payload_resp <= 1'd0;
		write_resp_buffer_sink_payload_id <= write_id_buffer_source_payload_id;
		write_id_buffer_source_ready <= 1'd1;
	end
// synthesis translate_off
	dummy_d_91 <= dummy_s;
// synthesis translate_on
end
assign bvalid = write_resp_buffer_source_valid;
assign write_resp_buffer_source_ready = bready;
assign b_first = write_resp_buffer_source_first;
assign b_last = write_resp_buffer_source_last;
assign bresp = write_resp_buffer_source_payload_resp;
assign bid = write_resp_buffer_source_payload_id;
assign write_w_buffer_queue = ((n_cmd_valid & n_cmd_ready) & n_cmd_payload_we);
assign write_w_buffer_dequeue = (write_w_buffer_source_valid & write_w_buffer_source_ready);
assign write_w_buffer_accept = (write_w_buffer_sink_valid & write_w_buffer_sink_ready);
assign write_can_write = (write_w_unclaimed != 1'd0);
assign write_resp_queue = (((n_cmd_valid & n_cmd_ready) & n_cmd_payload_we) & n_cmd_last);
assign write_resp_dequeue = (bvalid & bready);
assign write_can_resp = (write_resp_level != 5'd16);
assign write_cmd_request = ((write_aw_valid & write_can_write) & write_can_resp);
assign write_w_buffer_send = (write_w_buffer_level2 != 1'd0);
assign write_w_buffer_sink_first = w_first;
assign write_w_buffer_sink_last = wlast;
assign write_w_buffer_sink_payload_data = wdata;
assign write_w_buffer_sink_payload_strb = wstrb;
assign write_w_buffer_sink_param_id = w_param_id;
assign write_w_buffer_sink_param_dest = w_param_dest;
assign write_w_buffer_sink_param_user = w_param_user;

// synthesis translate_off
reg dummy_d_92;
// synthesis translate_on
always @(*) begin
	wready <= 1'd0;
	write_w_buffer_sink_valid <= 1'd0;
	if (write_axi_w_connect) begin
		write_w_buffer_sink_valid <= wvalid;
		wready <= write_w_buffer_sink_ready;
	end
// synthesis translate_off
	dummy_d_92 <= dummy_s;
// synthesis translate_on
end
assign n_wdata_valid = (write_w_buffer_source_valid & write_w_buffer_send);
assign n_wdata_payload_data = write_w_buffer_source_payload_data;
assign n_wdata_payload_we = write_w_buffer_source_payload_strb;
assign write_w_buffer_source_ready = (n_wdata_ready & write_w_buffer_send);
assign write_pipe_valid_sink_ready = ((~write_pipe_valid_source_valid) | write_pipe_valid_source_ready);
assign write_pipe_valid_sink_valid = write_sink_sink_valid;
assign write_sink_sink_ready = write_pipe_valid_sink_ready;
assign write_pipe_valid_sink_first = write_sink_sink_first;
assign write_pipe_valid_sink_last = write_sink_sink_last;
assign write_pipe_valid_sink_payload_addr = write_sink_sink_payload_addr;
assign write_pipe_valid_sink_payload_burst = write_sink_sink_payload_burst;
assign write_pipe_valid_sink_payload_len = write_sink_sink_payload_len;
assign write_pipe_valid_sink_payload_size = write_sink_sink_payload_size;
assign write_pipe_valid_sink_payload_lock = write_sink_sink_payload_lock;
assign write_pipe_valid_sink_payload_prot = write_sink_sink_payload_prot;
assign write_pipe_valid_sink_payload_cache = write_sink_sink_payload_cache;
assign write_pipe_valid_sink_payload_qos = write_sink_sink_payload_qos;
assign write_pipe_valid_sink_payload_region = write_sink_sink_payload_region;
assign write_pipe_valid_sink_param_id = write_sink_sink_param_id;
assign write_pipe_valid_sink_param_dest = write_sink_sink_param_dest;
assign write_pipe_valid_sink_param_user = write_sink_sink_param_user;
assign write_source_source_valid = write_pipe_valid_source_valid;
assign write_pipe_valid_source_ready = write_source_source_ready;
assign write_source_source_first = write_pipe_valid_source_first;
assign write_source_source_last = write_pipe_valid_source_last;
assign write_source_source_payload_addr = write_pipe_valid_source_payload_addr;
assign write_source_source_payload_burst = write_pipe_valid_source_payload_burst;
assign write_source_source_payload_len = write_pipe_valid_source_payload_len;
assign write_source_source_payload_size = write_pipe_valid_source_payload_size;
assign write_source_source_payload_lock = write_pipe_valid_source_payload_lock;
assign write_source_source_payload_prot = write_pipe_valid_source_payload_prot;
assign write_source_source_payload_cache = write_pipe_valid_source_payload_cache;
assign write_source_source_payload_qos = write_pipe_valid_source_payload_qos;
assign write_source_source_payload_region = write_pipe_valid_source_payload_region;
assign write_source_source_param_id = write_pipe_valid_source_param_id;
assign write_source_source_param_dest = write_pipe_valid_source_param_dest;
assign write_source_source_param_user = write_pipe_valid_source_param_user;
assign write_beat_size = (1'd1 <<< write_source_source_payload_size);
assign write_beat_wrap = (write_source_source_payload_len <<< write_source_source_payload_size);
assign write_aw_valid = (write_source_source_valid | (~write_aw_first));
assign write_aw_first = (write_beat_count == 1'd0);
assign write_aw_last = (write_beat_count == write_source_source_payload_len);
assign write_aw_payload_addr = ($signed({1'd0, write_source_source_payload_addr}) + write_beat_offset);
assign write_aw_param_id = write_source_source_param_id;

// synthesis translate_off
reg dummy_d_93;
// synthesis translate_on
always @(*) begin
	write_source_source_ready <= 1'd0;
	if (write_aw_ready) begin
		if (write_aw_last) begin
			write_source_source_ready <= 1'd1;
		end
	end
// synthesis translate_off
	dummy_d_93 <= dummy_s;
// synthesis translate_on
end
assign write_w_buffer_syncfifo_din = {write_w_buffer_fifo_in_last, write_w_buffer_fifo_in_first, write_w_buffer_fifo_in_param_user, write_w_buffer_fifo_in_param_dest, write_w_buffer_fifo_in_param_id, write_w_buffer_fifo_in_payload_strb, write_w_buffer_fifo_in_payload_data};
assign {write_w_buffer_fifo_out_last, write_w_buffer_fifo_out_first, write_w_buffer_fifo_out_param_user, write_w_buffer_fifo_out_param_dest, write_w_buffer_fifo_out_param_id, write_w_buffer_fifo_out_payload_strb, write_w_buffer_fifo_out_payload_data} = write_w_buffer_syncfifo_dout;
assign write_w_buffer_sink_ready = write_w_buffer_syncfifo_writable;
assign write_w_buffer_syncfifo_we = write_w_buffer_sink_valid;
assign write_w_buffer_fifo_in_first = write_w_buffer_sink_first;
assign write_w_buffer_fifo_in_last = write_w_buffer_sink_last;
assign write_w_buffer_fifo_in_payload_data = write_w_buffer_sink_payload_data;
assign write_w_buffer_fifo_in_payload_strb = write_w_buffer_sink_payload_strb;
assign write_w_buffer_fifo_in_param_id = write_w_buffer_sink_param_id;
assign write_w_buffer_fifo_in_param_dest = write_w_buffer_sink_param_dest;
assign write_w_buffer_fifo_in_param_user = write_w_buffer_sink_param_user;
assign write_w_buffer_source_valid = write_w_buffer_readable;
assign write_w_buffer_source_first = write_w_buffer_fifo_out_first;
assign write_w_buffer_source_last = write_w_buffer_fifo_out_last;
assign write_w_buffer_source_payload_data = write_w_buffer_fifo_out_payload_data;
assign write_w_buffer_source_payload_strb = write_w_buffer_fifo_out_payload_strb;
assign write_w_buffer_source_param_id = write_w_buffer_fifo_out_param_id;
assign write_w_buffer_source_param_dest = write_w_buffer_fifo_out_param_dest;
assign write_w_buffer_source_param_user = write_w_buffer_fifo_out_param_user;
assign write_w_buffer_re = write_w_buffer_source_ready;
assign write_w_buffer_syncfifo_re = (write_w_buffer_syncfifo_readable & ((~write_w_buffer_readable) | write_w_buffer_re));
assign write_w_buffer_level1 = (write_w_buffer_level0 + write_w_buffer_readable);

// synthesis translate_off
reg dummy_d_94;
// synthesis translate_on
always @(*) begin
	write_w_buffer_wrport_adr <= 4'd0;
	if (write_w_buffer_replace) begin
		write_w_buffer_wrport_adr <= (write_w_buffer_produce - 1'd1);
	end else begin
		write_w_buffer_wrport_adr <= write_w_buffer_produce;
	end
// synthesis translate_off
	dummy_d_94 <= dummy_s;
// synthesis translate_on
end
assign write_w_buffer_wrport_dat_w = write_w_buffer_syncfifo_din;
assign write_w_buffer_wrport_we = (write_w_buffer_syncfifo_we & (write_w_buffer_syncfifo_writable | write_w_buffer_replace));
assign write_w_buffer_do_read = (write_w_buffer_syncfifo_readable & write_w_buffer_syncfifo_re);
assign write_w_buffer_rdport_adr = write_w_buffer_consume;
assign write_w_buffer_syncfifo_dout = write_w_buffer_rdport_dat_r;
assign write_w_buffer_rdport_re = write_w_buffer_do_read;
assign write_w_buffer_syncfifo_writable = (write_w_buffer_level0 != 5'd16);
assign write_w_buffer_syncfifo_readable = (write_w_buffer_level0 != 1'd0);
assign write_id_buffer_syncfifo_din = {write_id_buffer_fifo_in_last, write_id_buffer_fifo_in_first, write_id_buffer_fifo_in_payload_id};
assign {write_id_buffer_fifo_out_last, write_id_buffer_fifo_out_first, write_id_buffer_fifo_out_payload_id} = write_id_buffer_syncfifo_dout;
assign write_id_buffer_sink_ready = write_id_buffer_syncfifo_writable;
assign write_id_buffer_syncfifo_we = write_id_buffer_sink_valid;
assign write_id_buffer_fifo_in_first = write_id_buffer_sink_first;
assign write_id_buffer_fifo_in_last = write_id_buffer_sink_last;
assign write_id_buffer_fifo_in_payload_id = write_id_buffer_sink_payload_id;
assign write_id_buffer_source_valid = write_id_buffer_syncfifo_readable;
assign write_id_buffer_source_first = write_id_buffer_fifo_out_first;
assign write_id_buffer_source_last = write_id_buffer_fifo_out_last;
assign write_id_buffer_source_payload_id = write_id_buffer_fifo_out_payload_id;
assign write_id_buffer_syncfifo_re = write_id_buffer_source_ready;

// synthesis translate_off
reg dummy_d_95;
// synthesis translate_on
always @(*) begin
	write_id_buffer_wrport_adr <= 4'd0;
	if (write_id_buffer_replace) begin
		write_id_buffer_wrport_adr <= (write_id_buffer_produce - 1'd1);
	end else begin
		write_id_buffer_wrport_adr <= write_id_buffer_produce;
	end
// synthesis translate_off
	dummy_d_95 <= dummy_s;
// synthesis translate_on
end
assign write_id_buffer_wrport_dat_w = write_id_buffer_syncfifo_din;
assign write_id_buffer_wrport_we = (write_id_buffer_syncfifo_we & (write_id_buffer_syncfifo_writable | write_id_buffer_replace));
assign write_id_buffer_do_read = (write_id_buffer_syncfifo_readable & write_id_buffer_syncfifo_re);
assign write_id_buffer_rdport_adr = write_id_buffer_consume;
assign write_id_buffer_syncfifo_dout = write_id_buffer_rdport_dat_r;
assign write_id_buffer_syncfifo_writable = (write_id_buffer_level != 5'd16);
assign write_id_buffer_syncfifo_readable = (write_id_buffer_level != 1'd0);
assign write_resp_buffer_syncfifo_din = {write_resp_buffer_fifo_in_last, write_resp_buffer_fifo_in_first, write_resp_buffer_fifo_in_payload_resp, write_resp_buffer_fifo_in_payload_id};
assign {write_resp_buffer_fifo_out_last, write_resp_buffer_fifo_out_first, write_resp_buffer_fifo_out_payload_resp, write_resp_buffer_fifo_out_payload_id} = write_resp_buffer_syncfifo_dout;
assign write_resp_buffer_sink_ready = write_resp_buffer_syncfifo_writable;
assign write_resp_buffer_syncfifo_we = write_resp_buffer_sink_valid;
assign write_resp_buffer_fifo_in_first = write_resp_buffer_sink_first;
assign write_resp_buffer_fifo_in_last = write_resp_buffer_sink_last;
assign write_resp_buffer_fifo_in_payload_id = write_resp_buffer_sink_payload_id;
assign write_resp_buffer_fifo_in_payload_resp = write_resp_buffer_sink_payload_resp;
assign write_resp_buffer_source_valid = write_resp_buffer_syncfifo_readable;
assign write_resp_buffer_source_first = write_resp_buffer_fifo_out_first;
assign write_resp_buffer_source_last = write_resp_buffer_fifo_out_last;
assign write_resp_buffer_source_payload_id = write_resp_buffer_fifo_out_payload_id;
assign write_resp_buffer_source_payload_resp = write_resp_buffer_fifo_out_payload_resp;
assign write_resp_buffer_syncfifo_re = write_resp_buffer_source_ready;

// synthesis translate_off
reg dummy_d_96;
// synthesis translate_on
always @(*) begin
	write_resp_buffer_wrport_adr <= 4'd0;
	if (write_resp_buffer_replace) begin
		write_resp_buffer_wrport_adr <= (write_resp_buffer_produce - 1'd1);
	end else begin
		write_resp_buffer_wrport_adr <= write_resp_buffer_produce;
	end
// synthesis translate_off
	dummy_d_96 <= dummy_s;
// synthesis translate_on
end
assign write_resp_buffer_wrport_dat_w = write_resp_buffer_syncfifo_din;
assign write_resp_buffer_wrport_we = (write_resp_buffer_syncfifo_we & (write_resp_buffer_syncfifo_writable | write_resp_buffer_replace));
assign write_resp_buffer_do_read = (write_resp_buffer_syncfifo_readable & write_resp_buffer_syncfifo_re);
assign write_resp_buffer_rdport_adr = write_resp_buffer_consume;
assign write_resp_buffer_syncfifo_dout = write_resp_buffer_rdport_dat_r;
assign write_resp_buffer_syncfifo_writable = (write_resp_buffer_level != 5'd16);
assign write_resp_buffer_syncfifo_readable = (write_resp_buffer_level != 1'd0);
assign read_sink_sink_valid = arvalid;
assign arready = read_sink_sink_ready;
assign read_sink_sink_first = ar_first;
assign read_sink_sink_last = ar_last;
assign read_sink_sink_payload_addr = araddr;
assign read_sink_sink_payload_burst = arburst;
assign read_sink_sink_payload_len = arlen;
assign read_sink_sink_payload_size = arsize;
assign read_sink_sink_payload_lock = ar_payload_lock;
assign read_sink_sink_payload_prot = ar_payload_prot;
assign read_sink_sink_payload_cache = ar_payload_cache;
assign read_sink_sink_payload_qos = ar_payload_qos;
assign read_sink_sink_payload_region = ar_payload_region;
assign read_sink_sink_param_id = arid;
assign read_sink_sink_param_dest = ar_param_dest;
assign read_sink_sink_param_user = ar_param_user;
assign read_r_buffer_queue = ((n_cmd_valid & n_cmd_ready) & (~n_cmd_payload_we));
assign read_r_buffer_dequeue = (read_r_buffer_source_valid & read_r_buffer_source_ready);
assign read_can_read = (read_r_buffer_level2 != 5'd16);
assign read_id_buffer_sink_valid = (read_ar_valid & read_ar_ready);
assign read_id_buffer_sink_last = read_ar_last;
assign read_id_buffer_sink_payload_id = read_ar_param_id;
assign rlast = read_id_buffer_source_last;
assign rid = read_id_buffer_source_payload_id;
assign read_id_buffer_source_ready = (rvalid & rready);
assign read_cmd_request = (read_ar_valid & read_can_read);

// synthesis translate_off
reg dummy_d_97;
// synthesis translate_on
always @(*) begin
	n_cmd_valid <= 1'd0;
	n_cmd_last <= 1'd0;
	n_cmd_payload_we <= 1'd0;
	n_cmd_payload_addr <= 27'd0;
	write_aw_ready <= 1'd0;
	read_ar_ready <= 1'd0;
	if ((write_cmd_request & write_cmd_grant)) begin
		n_cmd_valid <= 1'd1;
		n_cmd_last <= write_aw_last;
		n_cmd_payload_we <= 1'd1;
		n_cmd_payload_addr <= ((write_aw_payload_addr - 32'd2147483648) >>> 3'd5);
		if (n_cmd_ready) begin
			write_aw_ready <= 1'd1;
		end
	end
	if ((read_cmd_request & read_cmd_grant)) begin
		n_cmd_valid <= 1'd1;
		n_cmd_last <= read_ar_last;
		n_cmd_payload_we <= 1'd0;
		n_cmd_payload_addr <= ((read_ar_payload_addr - 32'd2147483648) >>> 3'd5);
		if (n_cmd_ready) begin
			read_ar_ready <= 1'd1;
		end
	end
// synthesis translate_off
	dummy_d_97 <= dummy_s;
// synthesis translate_on
end
assign read_r_buffer_sink_valid = n_rdata_valid;
assign n_rdata_ready = read_r_buffer_sink_ready;
assign read_r_buffer_sink_first = n_rdata_first;
assign read_r_buffer_sink_last = n_rdata_last;
assign read_r_buffer_sink_payload_data = n_rdata_payload_data;
assign rvalid = read_r_buffer_source_valid;
assign read_r_buffer_source_ready = rready;
assign r_first = read_r_buffer_source_first;
assign rdata = read_r_buffer_source_payload_data;
assign r_param_dest = read_r_buffer_source_param_dest;
assign r_param_user = read_r_buffer_source_param_user;

// synthesis translate_off
reg dummy_d_98;
// synthesis translate_on
always @(*) begin
	rresp <= 2'd0;
	rresp <= read_r_buffer_source_payload_resp;
	rresp <= 1'd0;
// synthesis translate_off
	dummy_d_98 <= dummy_s;
// synthesis translate_on
end
assign read_pipe_valid_sink_ready = ((~read_pipe_valid_source_valid) | read_pipe_valid_source_ready);
assign read_pipe_valid_sink_valid = read_sink_sink_valid;
assign read_sink_sink_ready = read_pipe_valid_sink_ready;
assign read_pipe_valid_sink_first = read_sink_sink_first;
assign read_pipe_valid_sink_last = read_sink_sink_last;
assign read_pipe_valid_sink_payload_addr = read_sink_sink_payload_addr;
assign read_pipe_valid_sink_payload_burst = read_sink_sink_payload_burst;
assign read_pipe_valid_sink_payload_len = read_sink_sink_payload_len;
assign read_pipe_valid_sink_payload_size = read_sink_sink_payload_size;
assign read_pipe_valid_sink_payload_lock = read_sink_sink_payload_lock;
assign read_pipe_valid_sink_payload_prot = read_sink_sink_payload_prot;
assign read_pipe_valid_sink_payload_cache = read_sink_sink_payload_cache;
assign read_pipe_valid_sink_payload_qos = read_sink_sink_payload_qos;
assign read_pipe_valid_sink_payload_region = read_sink_sink_payload_region;
assign read_pipe_valid_sink_param_id = read_sink_sink_param_id;
assign read_pipe_valid_sink_param_dest = read_sink_sink_param_dest;
assign read_pipe_valid_sink_param_user = read_sink_sink_param_user;
assign read_source_source_valid = read_pipe_valid_source_valid;
assign read_pipe_valid_source_ready = read_source_source_ready;
assign read_source_source_first = read_pipe_valid_source_first;
assign read_source_source_last = read_pipe_valid_source_last;
assign read_source_source_payload_addr = read_pipe_valid_source_payload_addr;
assign read_source_source_payload_burst = read_pipe_valid_source_payload_burst;
assign read_source_source_payload_len = read_pipe_valid_source_payload_len;
assign read_source_source_payload_size = read_pipe_valid_source_payload_size;
assign read_source_source_payload_lock = read_pipe_valid_source_payload_lock;
assign read_source_source_payload_prot = read_pipe_valid_source_payload_prot;
assign read_source_source_payload_cache = read_pipe_valid_source_payload_cache;
assign read_source_source_payload_qos = read_pipe_valid_source_payload_qos;
assign read_source_source_payload_region = read_pipe_valid_source_payload_region;
assign read_source_source_param_id = read_pipe_valid_source_param_id;
assign read_source_source_param_dest = read_pipe_valid_source_param_dest;
assign read_source_source_param_user = read_pipe_valid_source_param_user;
assign read_beat_size = (1'd1 <<< read_source_source_payload_size);
assign read_beat_wrap = (read_source_source_payload_len <<< read_source_source_payload_size);
assign read_ar_valid = (read_source_source_valid | (~read_ar_first));
assign read_ar_first = (read_beat_count == 1'd0);
assign read_ar_last = (read_beat_count == read_source_source_payload_len);
assign read_ar_payload_addr = ($signed({1'd0, read_source_source_payload_addr}) + read_beat_offset);
assign read_ar_param_id = read_source_source_param_id;

// synthesis translate_off
reg dummy_d_99;
// synthesis translate_on
always @(*) begin
	read_source_source_ready <= 1'd0;
	if (read_ar_ready) begin
		if (read_ar_last) begin
			read_source_source_ready <= 1'd1;
		end
	end
// synthesis translate_off
	dummy_d_99 <= dummy_s;
// synthesis translate_on
end
assign read_r_buffer_syncfifo_din = {read_r_buffer_fifo_in_last, read_r_buffer_fifo_in_first, read_r_buffer_fifo_in_param_user, read_r_buffer_fifo_in_param_dest, read_r_buffer_fifo_in_param_id, read_r_buffer_fifo_in_payload_data, read_r_buffer_fifo_in_payload_resp};
assign {read_r_buffer_fifo_out_last, read_r_buffer_fifo_out_first, read_r_buffer_fifo_out_param_user, read_r_buffer_fifo_out_param_dest, read_r_buffer_fifo_out_param_id, read_r_buffer_fifo_out_payload_data, read_r_buffer_fifo_out_payload_resp} = read_r_buffer_syncfifo_dout;
assign read_r_buffer_sink_ready = read_r_buffer_syncfifo_writable;
assign read_r_buffer_syncfifo_we = read_r_buffer_sink_valid;
assign read_r_buffer_fifo_in_first = read_r_buffer_sink_first;
assign read_r_buffer_fifo_in_last = read_r_buffer_sink_last;
assign read_r_buffer_fifo_in_payload_resp = read_r_buffer_sink_payload_resp;
assign read_r_buffer_fifo_in_payload_data = read_r_buffer_sink_payload_data;
assign read_r_buffer_fifo_in_param_id = read_r_buffer_sink_param_id;
assign read_r_buffer_fifo_in_param_dest = read_r_buffer_sink_param_dest;
assign read_r_buffer_fifo_in_param_user = read_r_buffer_sink_param_user;
assign read_r_buffer_source_valid = read_r_buffer_readable;
assign read_r_buffer_source_first = read_r_buffer_fifo_out_first;
assign read_r_buffer_source_last = read_r_buffer_fifo_out_last;
assign read_r_buffer_source_payload_resp = read_r_buffer_fifo_out_payload_resp;
assign read_r_buffer_source_payload_data = read_r_buffer_fifo_out_payload_data;
assign read_r_buffer_source_param_id = read_r_buffer_fifo_out_param_id;
assign read_r_buffer_source_param_dest = read_r_buffer_fifo_out_param_dest;
assign read_r_buffer_source_param_user = read_r_buffer_fifo_out_param_user;
assign read_r_buffer_re = read_r_buffer_source_ready;
assign read_r_buffer_syncfifo_re = (read_r_buffer_syncfifo_readable & ((~read_r_buffer_readable) | read_r_buffer_re));
assign read_r_buffer_level1 = (read_r_buffer_level0 + read_r_buffer_readable);

// synthesis translate_off
reg dummy_d_100;
// synthesis translate_on
always @(*) begin
	read_r_buffer_wrport_adr <= 4'd0;
	if (read_r_buffer_replace) begin
		read_r_buffer_wrport_adr <= (read_r_buffer_produce - 1'd1);
	end else begin
		read_r_buffer_wrport_adr <= read_r_buffer_produce;
	end
// synthesis translate_off
	dummy_d_100 <= dummy_s;
// synthesis translate_on
end
assign read_r_buffer_wrport_dat_w = read_r_buffer_syncfifo_din;
assign read_r_buffer_wrport_we = (read_r_buffer_syncfifo_we & (read_r_buffer_syncfifo_writable | read_r_buffer_replace));
assign read_r_buffer_do_read = (read_r_buffer_syncfifo_readable & read_r_buffer_syncfifo_re);
assign read_r_buffer_rdport_adr = read_r_buffer_consume;
assign read_r_buffer_syncfifo_dout = read_r_buffer_rdport_dat_r;
assign read_r_buffer_rdport_re = read_r_buffer_do_read;
assign read_r_buffer_syncfifo_writable = (read_r_buffer_level0 != 5'd16);
assign read_r_buffer_syncfifo_readable = (read_r_buffer_level0 != 1'd0);
assign read_id_buffer_syncfifo_din = {read_id_buffer_fifo_in_last, read_id_buffer_fifo_in_first, read_id_buffer_fifo_in_payload_id};
assign {read_id_buffer_fifo_out_last, read_id_buffer_fifo_out_first, read_id_buffer_fifo_out_payload_id} = read_id_buffer_syncfifo_dout;
assign read_id_buffer_sink_ready = read_id_buffer_syncfifo_writable;
assign read_id_buffer_syncfifo_we = read_id_buffer_sink_valid;
assign read_id_buffer_fifo_in_first = read_id_buffer_sink_first;
assign read_id_buffer_fifo_in_last = read_id_buffer_sink_last;
assign read_id_buffer_fifo_in_payload_id = read_id_buffer_sink_payload_id;
assign read_id_buffer_source_valid = read_id_buffer_syncfifo_readable;
assign read_id_buffer_source_first = read_id_buffer_fifo_out_first;
assign read_id_buffer_source_last = read_id_buffer_fifo_out_last;
assign read_id_buffer_source_payload_id = read_id_buffer_fifo_out_payload_id;
assign read_id_buffer_syncfifo_re = read_id_buffer_source_ready;

// synthesis translate_off
reg dummy_d_101;
// synthesis translate_on
always @(*) begin
	read_id_buffer_wrport_adr <= 4'd0;
	if (read_id_buffer_replace) begin
		read_id_buffer_wrport_adr <= (read_id_buffer_produce - 1'd1);
	end else begin
		read_id_buffer_wrport_adr <= read_id_buffer_produce;
	end
// synthesis translate_off
	dummy_d_101 <= dummy_s;
// synthesis translate_on
end
assign read_id_buffer_wrport_dat_w = read_id_buffer_syncfifo_din;
assign read_id_buffer_wrport_we = (read_id_buffer_syncfifo_we & (read_id_buffer_syncfifo_writable | read_id_buffer_replace));
assign read_id_buffer_do_read = (read_id_buffer_syncfifo_readable & read_id_buffer_syncfifo_re);
assign read_id_buffer_rdport_adr = read_id_buffer_consume;
assign read_id_buffer_syncfifo_dout = read_id_buffer_rdport_dat_r;
assign read_id_buffer_syncfifo_writable = (read_id_buffer_level != 5'd16);
assign read_id_buffer_syncfifo_readable = (read_id_buffer_level != 1'd0);

// synthesis translate_off
reg dummy_d_102;
// synthesis translate_on
always @(*) begin
	wsel_wrport_adr <= 5'd0;
	if (wsel_replace) begin
		wsel_wrport_adr <= (wsel_produce - 1'd1);
	end else begin
		wsel_wrport_adr <= wsel_produce;
	end
// synthesis translate_off
	dummy_d_102 <= dummy_s;
// synthesis translate_on
end
assign wsel_wrport_dat_w = wsel_syncfifo_din;
assign wsel_wrport_we = (wsel_syncfifo_we & (wsel_syncfifo_writable | wsel_replace));
assign wsel_do_read = (wsel_syncfifo_readable & wsel_syncfifo_re);
assign wsel_rdport_adr = wsel_consume;
assign wsel_syncfifo_dout = wsel_rdport_dat_r;
assign wsel_syncfifo_writable = (wsel_level != 5'd17);
assign wsel_syncfifo_readable = (wsel_level != 1'd0);

// synthesis translate_off
reg dummy_d_103;
// synthesis translate_on
always @(*) begin
	rsel_wrport_adr <= 5'd0;
	if (rsel_replace) begin
		rsel_wrport_adr <= (rsel_produce - 1'd1);
	end else begin
		rsel_wrport_adr <= rsel_produce;
	end
// synthesis translate_off
	dummy_d_103 <= dummy_s;
// synthesis translate_on
end
assign rsel_wrport_dat_w = rsel_syncfifo_din;
assign rsel_wrport_we = (rsel_syncfifo_we & (rsel_syncfifo_writable | rsel_replace));
assign rsel_do_read = (rsel_syncfifo_readable & rsel_syncfifo_re);
assign rsel_rdport_adr = rsel_consume;
assign rsel_syncfifo_dout = rsel_rdport_dat_r;
assign rsel_syncfifo_writable = (rsel_level != 5'd17);
assign rsel_syncfifo_readable = (rsel_level != 1'd0);

// synthesis translate_off
reg dummy_d_104;
// synthesis translate_on
always @(*) begin
	rhs_self0 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			rhs_self0 <= ctrl_choose_cmd_requests[0];
		end
		1'd1: begin
			rhs_self0 <= ctrl_choose_cmd_requests[1];
		end
		2'd2: begin
			rhs_self0 <= ctrl_choose_cmd_requests[2];
		end
		2'd3: begin
			rhs_self0 <= ctrl_choose_cmd_requests[3];
		end
		3'd4: begin
			rhs_self0 <= ctrl_choose_cmd_requests[4];
		end
		3'd5: begin
			rhs_self0 <= ctrl_choose_cmd_requests[5];
		end
		3'd6: begin
			rhs_self0 <= ctrl_choose_cmd_requests[6];
		end
		3'd7: begin
			rhs_self0 <= ctrl_choose_cmd_requests[7];
		end
		4'd8: begin
			rhs_self0 <= ctrl_choose_cmd_requests[8];
		end
		4'd9: begin
			rhs_self0 <= ctrl_choose_cmd_requests[9];
		end
		4'd10: begin
			rhs_self0 <= ctrl_choose_cmd_requests[10];
		end
		4'd11: begin
			rhs_self0 <= ctrl_choose_cmd_requests[11];
		end
		4'd12: begin
			rhs_self0 <= ctrl_choose_cmd_requests[12];
		end
		4'd13: begin
			rhs_self0 <= ctrl_choose_cmd_requests[13];
		end
		4'd14: begin
			rhs_self0 <= ctrl_choose_cmd_requests[14];
		end
		default: begin
			rhs_self0 <= ctrl_choose_cmd_requests[15];
		end
	endcase
// synthesis translate_off
	dummy_d_104 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_105;
// synthesis translate_on
always @(*) begin
	rhs_self1 <= 15'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			rhs_self1 <= ctrl_bankmachine0_cmd_payload_a;
		end
		1'd1: begin
			rhs_self1 <= ctrl_bankmachine1_cmd_payload_a;
		end
		2'd2: begin
			rhs_self1 <= ctrl_bankmachine2_cmd_payload_a;
		end
		2'd3: begin
			rhs_self1 <= ctrl_bankmachine3_cmd_payload_a;
		end
		3'd4: begin
			rhs_self1 <= ctrl_bankmachine4_cmd_payload_a;
		end
		3'd5: begin
			rhs_self1 <= ctrl_bankmachine5_cmd_payload_a;
		end
		3'd6: begin
			rhs_self1 <= ctrl_bankmachine6_cmd_payload_a;
		end
		3'd7: begin
			rhs_self1 <= ctrl_bankmachine7_cmd_payload_a;
		end
		4'd8: begin
			rhs_self1 <= ctrl_bankmachine8_cmd_payload_a;
		end
		4'd9: begin
			rhs_self1 <= ctrl_bankmachine9_cmd_payload_a;
		end
		4'd10: begin
			rhs_self1 <= ctrl_bankmachine10_cmd_payload_a;
		end
		4'd11: begin
			rhs_self1 <= ctrl_bankmachine11_cmd_payload_a;
		end
		4'd12: begin
			rhs_self1 <= ctrl_bankmachine12_cmd_payload_a;
		end
		4'd13: begin
			rhs_self1 <= ctrl_bankmachine13_cmd_payload_a;
		end
		4'd14: begin
			rhs_self1 <= ctrl_bankmachine14_cmd_payload_a;
		end
		default: begin
			rhs_self1 <= ctrl_bankmachine15_cmd_payload_a;
		end
	endcase
// synthesis translate_off
	dummy_d_105 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_106;
// synthesis translate_on
always @(*) begin
	rhs_self2 <= 4'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			rhs_self2 <= ctrl_bankmachine0_cmd_payload_ba;
		end
		1'd1: begin
			rhs_self2 <= ctrl_bankmachine1_cmd_payload_ba;
		end
		2'd2: begin
			rhs_self2 <= ctrl_bankmachine2_cmd_payload_ba;
		end
		2'd3: begin
			rhs_self2 <= ctrl_bankmachine3_cmd_payload_ba;
		end
		3'd4: begin
			rhs_self2 <= ctrl_bankmachine4_cmd_payload_ba;
		end
		3'd5: begin
			rhs_self2 <= ctrl_bankmachine5_cmd_payload_ba;
		end
		3'd6: begin
			rhs_self2 <= ctrl_bankmachine6_cmd_payload_ba;
		end
		3'd7: begin
			rhs_self2 <= ctrl_bankmachine7_cmd_payload_ba;
		end
		4'd8: begin
			rhs_self2 <= ctrl_bankmachine8_cmd_payload_ba;
		end
		4'd9: begin
			rhs_self2 <= ctrl_bankmachine9_cmd_payload_ba;
		end
		4'd10: begin
			rhs_self2 <= ctrl_bankmachine10_cmd_payload_ba;
		end
		4'd11: begin
			rhs_self2 <= ctrl_bankmachine11_cmd_payload_ba;
		end
		4'd12: begin
			rhs_self2 <= ctrl_bankmachine12_cmd_payload_ba;
		end
		4'd13: begin
			rhs_self2 <= ctrl_bankmachine13_cmd_payload_ba;
		end
		4'd14: begin
			rhs_self2 <= ctrl_bankmachine14_cmd_payload_ba;
		end
		default: begin
			rhs_self2 <= ctrl_bankmachine15_cmd_payload_ba;
		end
	endcase
// synthesis translate_off
	dummy_d_106 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_107;
// synthesis translate_on
always @(*) begin
	rhs_self3 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			rhs_self3 <= ctrl_bankmachine0_cmd_payload_is_read;
		end
		1'd1: begin
			rhs_self3 <= ctrl_bankmachine1_cmd_payload_is_read;
		end
		2'd2: begin
			rhs_self3 <= ctrl_bankmachine2_cmd_payload_is_read;
		end
		2'd3: begin
			rhs_self3 <= ctrl_bankmachine3_cmd_payload_is_read;
		end
		3'd4: begin
			rhs_self3 <= ctrl_bankmachine4_cmd_payload_is_read;
		end
		3'd5: begin
			rhs_self3 <= ctrl_bankmachine5_cmd_payload_is_read;
		end
		3'd6: begin
			rhs_self3 <= ctrl_bankmachine6_cmd_payload_is_read;
		end
		3'd7: begin
			rhs_self3 <= ctrl_bankmachine7_cmd_payload_is_read;
		end
		4'd8: begin
			rhs_self3 <= ctrl_bankmachine8_cmd_payload_is_read;
		end
		4'd9: begin
			rhs_self3 <= ctrl_bankmachine9_cmd_payload_is_read;
		end
		4'd10: begin
			rhs_self3 <= ctrl_bankmachine10_cmd_payload_is_read;
		end
		4'd11: begin
			rhs_self3 <= ctrl_bankmachine11_cmd_payload_is_read;
		end
		4'd12: begin
			rhs_self3 <= ctrl_bankmachine12_cmd_payload_is_read;
		end
		4'd13: begin
			rhs_self3 <= ctrl_bankmachine13_cmd_payload_is_read;
		end
		4'd14: begin
			rhs_self3 <= ctrl_bankmachine14_cmd_payload_is_read;
		end
		default: begin
			rhs_self3 <= ctrl_bankmachine15_cmd_payload_is_read;
		end
	endcase
// synthesis translate_off
	dummy_d_107 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_108;
// synthesis translate_on
always @(*) begin
	rhs_self4 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			rhs_self4 <= ctrl_bankmachine0_cmd_payload_is_write;
		end
		1'd1: begin
			rhs_self4 <= ctrl_bankmachine1_cmd_payload_is_write;
		end
		2'd2: begin
			rhs_self4 <= ctrl_bankmachine2_cmd_payload_is_write;
		end
		2'd3: begin
			rhs_self4 <= ctrl_bankmachine3_cmd_payload_is_write;
		end
		3'd4: begin
			rhs_self4 <= ctrl_bankmachine4_cmd_payload_is_write;
		end
		3'd5: begin
			rhs_self4 <= ctrl_bankmachine5_cmd_payload_is_write;
		end
		3'd6: begin
			rhs_self4 <= ctrl_bankmachine6_cmd_payload_is_write;
		end
		3'd7: begin
			rhs_self4 <= ctrl_bankmachine7_cmd_payload_is_write;
		end
		4'd8: begin
			rhs_self4 <= ctrl_bankmachine8_cmd_payload_is_write;
		end
		4'd9: begin
			rhs_self4 <= ctrl_bankmachine9_cmd_payload_is_write;
		end
		4'd10: begin
			rhs_self4 <= ctrl_bankmachine10_cmd_payload_is_write;
		end
		4'd11: begin
			rhs_self4 <= ctrl_bankmachine11_cmd_payload_is_write;
		end
		4'd12: begin
			rhs_self4 <= ctrl_bankmachine12_cmd_payload_is_write;
		end
		4'd13: begin
			rhs_self4 <= ctrl_bankmachine13_cmd_payload_is_write;
		end
		4'd14: begin
			rhs_self4 <= ctrl_bankmachine14_cmd_payload_is_write;
		end
		default: begin
			rhs_self4 <= ctrl_bankmachine15_cmd_payload_is_write;
		end
	endcase
// synthesis translate_off
	dummy_d_108 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_109;
// synthesis translate_on
always @(*) begin
	rhs_self5 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			rhs_self5 <= ctrl_bankmachine0_cmd_payload_is_cmd;
		end
		1'd1: begin
			rhs_self5 <= ctrl_bankmachine1_cmd_payload_is_cmd;
		end
		2'd2: begin
			rhs_self5 <= ctrl_bankmachine2_cmd_payload_is_cmd;
		end
		2'd3: begin
			rhs_self5 <= ctrl_bankmachine3_cmd_payload_is_cmd;
		end
		3'd4: begin
			rhs_self5 <= ctrl_bankmachine4_cmd_payload_is_cmd;
		end
		3'd5: begin
			rhs_self5 <= ctrl_bankmachine5_cmd_payload_is_cmd;
		end
		3'd6: begin
			rhs_self5 <= ctrl_bankmachine6_cmd_payload_is_cmd;
		end
		3'd7: begin
			rhs_self5 <= ctrl_bankmachine7_cmd_payload_is_cmd;
		end
		4'd8: begin
			rhs_self5 <= ctrl_bankmachine8_cmd_payload_is_cmd;
		end
		4'd9: begin
			rhs_self5 <= ctrl_bankmachine9_cmd_payload_is_cmd;
		end
		4'd10: begin
			rhs_self5 <= ctrl_bankmachine10_cmd_payload_is_cmd;
		end
		4'd11: begin
			rhs_self5 <= ctrl_bankmachine11_cmd_payload_is_cmd;
		end
		4'd12: begin
			rhs_self5 <= ctrl_bankmachine12_cmd_payload_is_cmd;
		end
		4'd13: begin
			rhs_self5 <= ctrl_bankmachine13_cmd_payload_is_cmd;
		end
		4'd14: begin
			rhs_self5 <= ctrl_bankmachine14_cmd_payload_is_cmd;
		end
		default: begin
			rhs_self5 <= ctrl_bankmachine15_cmd_payload_is_cmd;
		end
	endcase
// synthesis translate_off
	dummy_d_109 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_110;
// synthesis translate_on
always @(*) begin
	t_self0 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			t_self0 <= ctrl_bankmachine0_cmd_payload_cas;
		end
		1'd1: begin
			t_self0 <= ctrl_bankmachine1_cmd_payload_cas;
		end
		2'd2: begin
			t_self0 <= ctrl_bankmachine2_cmd_payload_cas;
		end
		2'd3: begin
			t_self0 <= ctrl_bankmachine3_cmd_payload_cas;
		end
		3'd4: begin
			t_self0 <= ctrl_bankmachine4_cmd_payload_cas;
		end
		3'd5: begin
			t_self0 <= ctrl_bankmachine5_cmd_payload_cas;
		end
		3'd6: begin
			t_self0 <= ctrl_bankmachine6_cmd_payload_cas;
		end
		3'd7: begin
			t_self0 <= ctrl_bankmachine7_cmd_payload_cas;
		end
		4'd8: begin
			t_self0 <= ctrl_bankmachine8_cmd_payload_cas;
		end
		4'd9: begin
			t_self0 <= ctrl_bankmachine9_cmd_payload_cas;
		end
		4'd10: begin
			t_self0 <= ctrl_bankmachine10_cmd_payload_cas;
		end
		4'd11: begin
			t_self0 <= ctrl_bankmachine11_cmd_payload_cas;
		end
		4'd12: begin
			t_self0 <= ctrl_bankmachine12_cmd_payload_cas;
		end
		4'd13: begin
			t_self0 <= ctrl_bankmachine13_cmd_payload_cas;
		end
		4'd14: begin
			t_self0 <= ctrl_bankmachine14_cmd_payload_cas;
		end
		default: begin
			t_self0 <= ctrl_bankmachine15_cmd_payload_cas;
		end
	endcase
// synthesis translate_off
	dummy_d_110 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_111;
// synthesis translate_on
always @(*) begin
	t_self1 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			t_self1 <= ctrl_bankmachine0_cmd_payload_ras;
		end
		1'd1: begin
			t_self1 <= ctrl_bankmachine1_cmd_payload_ras;
		end
		2'd2: begin
			t_self1 <= ctrl_bankmachine2_cmd_payload_ras;
		end
		2'd3: begin
			t_self1 <= ctrl_bankmachine3_cmd_payload_ras;
		end
		3'd4: begin
			t_self1 <= ctrl_bankmachine4_cmd_payload_ras;
		end
		3'd5: begin
			t_self1 <= ctrl_bankmachine5_cmd_payload_ras;
		end
		3'd6: begin
			t_self1 <= ctrl_bankmachine6_cmd_payload_ras;
		end
		3'd7: begin
			t_self1 <= ctrl_bankmachine7_cmd_payload_ras;
		end
		4'd8: begin
			t_self1 <= ctrl_bankmachine8_cmd_payload_ras;
		end
		4'd9: begin
			t_self1 <= ctrl_bankmachine9_cmd_payload_ras;
		end
		4'd10: begin
			t_self1 <= ctrl_bankmachine10_cmd_payload_ras;
		end
		4'd11: begin
			t_self1 <= ctrl_bankmachine11_cmd_payload_ras;
		end
		4'd12: begin
			t_self1 <= ctrl_bankmachine12_cmd_payload_ras;
		end
		4'd13: begin
			t_self1 <= ctrl_bankmachine13_cmd_payload_ras;
		end
		4'd14: begin
			t_self1 <= ctrl_bankmachine14_cmd_payload_ras;
		end
		default: begin
			t_self1 <= ctrl_bankmachine15_cmd_payload_ras;
		end
	endcase
// synthesis translate_off
	dummy_d_111 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_112;
// synthesis translate_on
always @(*) begin
	t_self2 <= 1'd0;
	case (ctrl_choose_cmd_grant)
		1'd0: begin
			t_self2 <= ctrl_bankmachine0_cmd_payload_we;
		end
		1'd1: begin
			t_self2 <= ctrl_bankmachine1_cmd_payload_we;
		end
		2'd2: begin
			t_self2 <= ctrl_bankmachine2_cmd_payload_we;
		end
		2'd3: begin
			t_self2 <= ctrl_bankmachine3_cmd_payload_we;
		end
		3'd4: begin
			t_self2 <= ctrl_bankmachine4_cmd_payload_we;
		end
		3'd5: begin
			t_self2 <= ctrl_bankmachine5_cmd_payload_we;
		end
		3'd6: begin
			t_self2 <= ctrl_bankmachine6_cmd_payload_we;
		end
		3'd7: begin
			t_self2 <= ctrl_bankmachine7_cmd_payload_we;
		end
		4'd8: begin
			t_self2 <= ctrl_bankmachine8_cmd_payload_we;
		end
		4'd9: begin
			t_self2 <= ctrl_bankmachine9_cmd_payload_we;
		end
		4'd10: begin
			t_self2 <= ctrl_bankmachine10_cmd_payload_we;
		end
		4'd11: begin
			t_self2 <= ctrl_bankmachine11_cmd_payload_we;
		end
		4'd12: begin
			t_self2 <= ctrl_bankmachine12_cmd_payload_we;
		end
		4'd13: begin
			t_self2 <= ctrl_bankmachine13_cmd_payload_we;
		end
		4'd14: begin
			t_self2 <= ctrl_bankmachine14_cmd_payload_we;
		end
		default: begin
			t_self2 <= ctrl_bankmachine15_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_112 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_113;
// synthesis translate_on
always @(*) begin
	rhs_self6 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			rhs_self6 <= ctrl_choose_req_requests[0];
		end
		1'd1: begin
			rhs_self6 <= ctrl_choose_req_requests[1];
		end
		2'd2: begin
			rhs_self6 <= ctrl_choose_req_requests[2];
		end
		2'd3: begin
			rhs_self6 <= ctrl_choose_req_requests[3];
		end
		3'd4: begin
			rhs_self6 <= ctrl_choose_req_requests[4];
		end
		3'd5: begin
			rhs_self6 <= ctrl_choose_req_requests[5];
		end
		3'd6: begin
			rhs_self6 <= ctrl_choose_req_requests[6];
		end
		3'd7: begin
			rhs_self6 <= ctrl_choose_req_requests[7];
		end
		4'd8: begin
			rhs_self6 <= ctrl_choose_req_requests[8];
		end
		4'd9: begin
			rhs_self6 <= ctrl_choose_req_requests[9];
		end
		4'd10: begin
			rhs_self6 <= ctrl_choose_req_requests[10];
		end
		4'd11: begin
			rhs_self6 <= ctrl_choose_req_requests[11];
		end
		4'd12: begin
			rhs_self6 <= ctrl_choose_req_requests[12];
		end
		4'd13: begin
			rhs_self6 <= ctrl_choose_req_requests[13];
		end
		4'd14: begin
			rhs_self6 <= ctrl_choose_req_requests[14];
		end
		default: begin
			rhs_self6 <= ctrl_choose_req_requests[15];
		end
	endcase
// synthesis translate_off
	dummy_d_113 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_114;
// synthesis translate_on
always @(*) begin
	rhs_self7 <= 15'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			rhs_self7 <= ctrl_bankmachine0_cmd_payload_a;
		end
		1'd1: begin
			rhs_self7 <= ctrl_bankmachine1_cmd_payload_a;
		end
		2'd2: begin
			rhs_self7 <= ctrl_bankmachine2_cmd_payload_a;
		end
		2'd3: begin
			rhs_self7 <= ctrl_bankmachine3_cmd_payload_a;
		end
		3'd4: begin
			rhs_self7 <= ctrl_bankmachine4_cmd_payload_a;
		end
		3'd5: begin
			rhs_self7 <= ctrl_bankmachine5_cmd_payload_a;
		end
		3'd6: begin
			rhs_self7 <= ctrl_bankmachine6_cmd_payload_a;
		end
		3'd7: begin
			rhs_self7 <= ctrl_bankmachine7_cmd_payload_a;
		end
		4'd8: begin
			rhs_self7 <= ctrl_bankmachine8_cmd_payload_a;
		end
		4'd9: begin
			rhs_self7 <= ctrl_bankmachine9_cmd_payload_a;
		end
		4'd10: begin
			rhs_self7 <= ctrl_bankmachine10_cmd_payload_a;
		end
		4'd11: begin
			rhs_self7 <= ctrl_bankmachine11_cmd_payload_a;
		end
		4'd12: begin
			rhs_self7 <= ctrl_bankmachine12_cmd_payload_a;
		end
		4'd13: begin
			rhs_self7 <= ctrl_bankmachine13_cmd_payload_a;
		end
		4'd14: begin
			rhs_self7 <= ctrl_bankmachine14_cmd_payload_a;
		end
		default: begin
			rhs_self7 <= ctrl_bankmachine15_cmd_payload_a;
		end
	endcase
// synthesis translate_off
	dummy_d_114 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_115;
// synthesis translate_on
always @(*) begin
	rhs_self8 <= 4'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			rhs_self8 <= ctrl_bankmachine0_cmd_payload_ba;
		end
		1'd1: begin
			rhs_self8 <= ctrl_bankmachine1_cmd_payload_ba;
		end
		2'd2: begin
			rhs_self8 <= ctrl_bankmachine2_cmd_payload_ba;
		end
		2'd3: begin
			rhs_self8 <= ctrl_bankmachine3_cmd_payload_ba;
		end
		3'd4: begin
			rhs_self8 <= ctrl_bankmachine4_cmd_payload_ba;
		end
		3'd5: begin
			rhs_self8 <= ctrl_bankmachine5_cmd_payload_ba;
		end
		3'd6: begin
			rhs_self8 <= ctrl_bankmachine6_cmd_payload_ba;
		end
		3'd7: begin
			rhs_self8 <= ctrl_bankmachine7_cmd_payload_ba;
		end
		4'd8: begin
			rhs_self8 <= ctrl_bankmachine8_cmd_payload_ba;
		end
		4'd9: begin
			rhs_self8 <= ctrl_bankmachine9_cmd_payload_ba;
		end
		4'd10: begin
			rhs_self8 <= ctrl_bankmachine10_cmd_payload_ba;
		end
		4'd11: begin
			rhs_self8 <= ctrl_bankmachine11_cmd_payload_ba;
		end
		4'd12: begin
			rhs_self8 <= ctrl_bankmachine12_cmd_payload_ba;
		end
		4'd13: begin
			rhs_self8 <= ctrl_bankmachine13_cmd_payload_ba;
		end
		4'd14: begin
			rhs_self8 <= ctrl_bankmachine14_cmd_payload_ba;
		end
		default: begin
			rhs_self8 <= ctrl_bankmachine15_cmd_payload_ba;
		end
	endcase
// synthesis translate_off
	dummy_d_115 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_116;
// synthesis translate_on
always @(*) begin
	rhs_self9 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			rhs_self9 <= ctrl_bankmachine0_cmd_payload_is_read;
		end
		1'd1: begin
			rhs_self9 <= ctrl_bankmachine1_cmd_payload_is_read;
		end
		2'd2: begin
			rhs_self9 <= ctrl_bankmachine2_cmd_payload_is_read;
		end
		2'd3: begin
			rhs_self9 <= ctrl_bankmachine3_cmd_payload_is_read;
		end
		3'd4: begin
			rhs_self9 <= ctrl_bankmachine4_cmd_payload_is_read;
		end
		3'd5: begin
			rhs_self9 <= ctrl_bankmachine5_cmd_payload_is_read;
		end
		3'd6: begin
			rhs_self9 <= ctrl_bankmachine6_cmd_payload_is_read;
		end
		3'd7: begin
			rhs_self9 <= ctrl_bankmachine7_cmd_payload_is_read;
		end
		4'd8: begin
			rhs_self9 <= ctrl_bankmachine8_cmd_payload_is_read;
		end
		4'd9: begin
			rhs_self9 <= ctrl_bankmachine9_cmd_payload_is_read;
		end
		4'd10: begin
			rhs_self9 <= ctrl_bankmachine10_cmd_payload_is_read;
		end
		4'd11: begin
			rhs_self9 <= ctrl_bankmachine11_cmd_payload_is_read;
		end
		4'd12: begin
			rhs_self9 <= ctrl_bankmachine12_cmd_payload_is_read;
		end
		4'd13: begin
			rhs_self9 <= ctrl_bankmachine13_cmd_payload_is_read;
		end
		4'd14: begin
			rhs_self9 <= ctrl_bankmachine14_cmd_payload_is_read;
		end
		default: begin
			rhs_self9 <= ctrl_bankmachine15_cmd_payload_is_read;
		end
	endcase
// synthesis translate_off
	dummy_d_116 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_117;
// synthesis translate_on
always @(*) begin
	rhs_self10 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			rhs_self10 <= ctrl_bankmachine0_cmd_payload_is_write;
		end
		1'd1: begin
			rhs_self10 <= ctrl_bankmachine1_cmd_payload_is_write;
		end
		2'd2: begin
			rhs_self10 <= ctrl_bankmachine2_cmd_payload_is_write;
		end
		2'd3: begin
			rhs_self10 <= ctrl_bankmachine3_cmd_payload_is_write;
		end
		3'd4: begin
			rhs_self10 <= ctrl_bankmachine4_cmd_payload_is_write;
		end
		3'd5: begin
			rhs_self10 <= ctrl_bankmachine5_cmd_payload_is_write;
		end
		3'd6: begin
			rhs_self10 <= ctrl_bankmachine6_cmd_payload_is_write;
		end
		3'd7: begin
			rhs_self10 <= ctrl_bankmachine7_cmd_payload_is_write;
		end
		4'd8: begin
			rhs_self10 <= ctrl_bankmachine8_cmd_payload_is_write;
		end
		4'd9: begin
			rhs_self10 <= ctrl_bankmachine9_cmd_payload_is_write;
		end
		4'd10: begin
			rhs_self10 <= ctrl_bankmachine10_cmd_payload_is_write;
		end
		4'd11: begin
			rhs_self10 <= ctrl_bankmachine11_cmd_payload_is_write;
		end
		4'd12: begin
			rhs_self10 <= ctrl_bankmachine12_cmd_payload_is_write;
		end
		4'd13: begin
			rhs_self10 <= ctrl_bankmachine13_cmd_payload_is_write;
		end
		4'd14: begin
			rhs_self10 <= ctrl_bankmachine14_cmd_payload_is_write;
		end
		default: begin
			rhs_self10 <= ctrl_bankmachine15_cmd_payload_is_write;
		end
	endcase
// synthesis translate_off
	dummy_d_117 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_118;
// synthesis translate_on
always @(*) begin
	rhs_self11 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			rhs_self11 <= ctrl_bankmachine0_cmd_payload_is_cmd;
		end
		1'd1: begin
			rhs_self11 <= ctrl_bankmachine1_cmd_payload_is_cmd;
		end
		2'd2: begin
			rhs_self11 <= ctrl_bankmachine2_cmd_payload_is_cmd;
		end
		2'd3: begin
			rhs_self11 <= ctrl_bankmachine3_cmd_payload_is_cmd;
		end
		3'd4: begin
			rhs_self11 <= ctrl_bankmachine4_cmd_payload_is_cmd;
		end
		3'd5: begin
			rhs_self11 <= ctrl_bankmachine5_cmd_payload_is_cmd;
		end
		3'd6: begin
			rhs_self11 <= ctrl_bankmachine6_cmd_payload_is_cmd;
		end
		3'd7: begin
			rhs_self11 <= ctrl_bankmachine7_cmd_payload_is_cmd;
		end
		4'd8: begin
			rhs_self11 <= ctrl_bankmachine8_cmd_payload_is_cmd;
		end
		4'd9: begin
			rhs_self11 <= ctrl_bankmachine9_cmd_payload_is_cmd;
		end
		4'd10: begin
			rhs_self11 <= ctrl_bankmachine10_cmd_payload_is_cmd;
		end
		4'd11: begin
			rhs_self11 <= ctrl_bankmachine11_cmd_payload_is_cmd;
		end
		4'd12: begin
			rhs_self11 <= ctrl_bankmachine12_cmd_payload_is_cmd;
		end
		4'd13: begin
			rhs_self11 <= ctrl_bankmachine13_cmd_payload_is_cmd;
		end
		4'd14: begin
			rhs_self11 <= ctrl_bankmachine14_cmd_payload_is_cmd;
		end
		default: begin
			rhs_self11 <= ctrl_bankmachine15_cmd_payload_is_cmd;
		end
	endcase
// synthesis translate_off
	dummy_d_118 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_119;
// synthesis translate_on
always @(*) begin
	t_self3 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			t_self3 <= ctrl_bankmachine0_cmd_payload_cas;
		end
		1'd1: begin
			t_self3 <= ctrl_bankmachine1_cmd_payload_cas;
		end
		2'd2: begin
			t_self3 <= ctrl_bankmachine2_cmd_payload_cas;
		end
		2'd3: begin
			t_self3 <= ctrl_bankmachine3_cmd_payload_cas;
		end
		3'd4: begin
			t_self3 <= ctrl_bankmachine4_cmd_payload_cas;
		end
		3'd5: begin
			t_self3 <= ctrl_bankmachine5_cmd_payload_cas;
		end
		3'd6: begin
			t_self3 <= ctrl_bankmachine6_cmd_payload_cas;
		end
		3'd7: begin
			t_self3 <= ctrl_bankmachine7_cmd_payload_cas;
		end
		4'd8: begin
			t_self3 <= ctrl_bankmachine8_cmd_payload_cas;
		end
		4'd9: begin
			t_self3 <= ctrl_bankmachine9_cmd_payload_cas;
		end
		4'd10: begin
			t_self3 <= ctrl_bankmachine10_cmd_payload_cas;
		end
		4'd11: begin
			t_self3 <= ctrl_bankmachine11_cmd_payload_cas;
		end
		4'd12: begin
			t_self3 <= ctrl_bankmachine12_cmd_payload_cas;
		end
		4'd13: begin
			t_self3 <= ctrl_bankmachine13_cmd_payload_cas;
		end
		4'd14: begin
			t_self3 <= ctrl_bankmachine14_cmd_payload_cas;
		end
		default: begin
			t_self3 <= ctrl_bankmachine15_cmd_payload_cas;
		end
	endcase
// synthesis translate_off
	dummy_d_119 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_120;
// synthesis translate_on
always @(*) begin
	t_self4 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			t_self4 <= ctrl_bankmachine0_cmd_payload_ras;
		end
		1'd1: begin
			t_self4 <= ctrl_bankmachine1_cmd_payload_ras;
		end
		2'd2: begin
			t_self4 <= ctrl_bankmachine2_cmd_payload_ras;
		end
		2'd3: begin
			t_self4 <= ctrl_bankmachine3_cmd_payload_ras;
		end
		3'd4: begin
			t_self4 <= ctrl_bankmachine4_cmd_payload_ras;
		end
		3'd5: begin
			t_self4 <= ctrl_bankmachine5_cmd_payload_ras;
		end
		3'd6: begin
			t_self4 <= ctrl_bankmachine6_cmd_payload_ras;
		end
		3'd7: begin
			t_self4 <= ctrl_bankmachine7_cmd_payload_ras;
		end
		4'd8: begin
			t_self4 <= ctrl_bankmachine8_cmd_payload_ras;
		end
		4'd9: begin
			t_self4 <= ctrl_bankmachine9_cmd_payload_ras;
		end
		4'd10: begin
			t_self4 <= ctrl_bankmachine10_cmd_payload_ras;
		end
		4'd11: begin
			t_self4 <= ctrl_bankmachine11_cmd_payload_ras;
		end
		4'd12: begin
			t_self4 <= ctrl_bankmachine12_cmd_payload_ras;
		end
		4'd13: begin
			t_self4 <= ctrl_bankmachine13_cmd_payload_ras;
		end
		4'd14: begin
			t_self4 <= ctrl_bankmachine14_cmd_payload_ras;
		end
		default: begin
			t_self4 <= ctrl_bankmachine15_cmd_payload_ras;
		end
	endcase
// synthesis translate_off
	dummy_d_120 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_121;
// synthesis translate_on
always @(*) begin
	t_self5 <= 1'd0;
	case (ctrl_choose_req_grant)
		1'd0: begin
			t_self5 <= ctrl_bankmachine0_cmd_payload_we;
		end
		1'd1: begin
			t_self5 <= ctrl_bankmachine1_cmd_payload_we;
		end
		2'd2: begin
			t_self5 <= ctrl_bankmachine2_cmd_payload_we;
		end
		2'd3: begin
			t_self5 <= ctrl_bankmachine3_cmd_payload_we;
		end
		3'd4: begin
			t_self5 <= ctrl_bankmachine4_cmd_payload_we;
		end
		3'd5: begin
			t_self5 <= ctrl_bankmachine5_cmd_payload_we;
		end
		3'd6: begin
			t_self5 <= ctrl_bankmachine6_cmd_payload_we;
		end
		3'd7: begin
			t_self5 <= ctrl_bankmachine7_cmd_payload_we;
		end
		4'd8: begin
			t_self5 <= ctrl_bankmachine8_cmd_payload_we;
		end
		4'd9: begin
			t_self5 <= ctrl_bankmachine9_cmd_payload_we;
		end
		4'd10: begin
			t_self5 <= ctrl_bankmachine10_cmd_payload_we;
		end
		4'd11: begin
			t_self5 <= ctrl_bankmachine11_cmd_payload_we;
		end
		4'd12: begin
			t_self5 <= ctrl_bankmachine12_cmd_payload_we;
		end
		4'd13: begin
			t_self5 <= ctrl_bankmachine13_cmd_payload_we;
		end
		4'd14: begin
			t_self5 <= ctrl_bankmachine14_cmd_payload_we;
		end
		default: begin
			t_self5 <= ctrl_bankmachine15_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_121 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_122;
// synthesis translate_on
always @(*) begin
	rhs_self12 <= 22'd0;
	case (roundrobin0_grant)
		default: begin
			rhs_self12 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_122 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_123;
// synthesis translate_on
always @(*) begin
	rhs_self13 <= 1'd0;
	case (roundrobin0_grant)
		default: begin
			rhs_self13 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_123 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_124;
// synthesis translate_on
always @(*) begin
	rhs_self14 <= 1'd0;
	case (roundrobin0_grant)
		default: begin
			rhs_self14 <= (((p_cmd_payload_addr[10:7] == 1'd0) & (~(((((((((((((((locked0 | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_124 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_125;
// synthesis translate_on
always @(*) begin
	rhs_self15 <= 22'd0;
	case (roundrobin1_grant)
		default: begin
			rhs_self15 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_125 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_126;
// synthesis translate_on
always @(*) begin
	rhs_self16 <= 1'd0;
	case (roundrobin1_grant)
		default: begin
			rhs_self16 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_126 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_127;
// synthesis translate_on
always @(*) begin
	rhs_self17 <= 1'd0;
	case (roundrobin1_grant)
		default: begin
			rhs_self17 <= (((p_cmd_payload_addr[10:7] == 1'd1) & (~(((((((((((((((locked1 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_127 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_128;
// synthesis translate_on
always @(*) begin
	rhs_self18 <= 22'd0;
	case (roundrobin2_grant)
		default: begin
			rhs_self18 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_128 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_129;
// synthesis translate_on
always @(*) begin
	rhs_self19 <= 1'd0;
	case (roundrobin2_grant)
		default: begin
			rhs_self19 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_129 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_130;
// synthesis translate_on
always @(*) begin
	rhs_self20 <= 1'd0;
	case (roundrobin2_grant)
		default: begin
			rhs_self20 <= (((p_cmd_payload_addr[10:7] == 2'd2) & (~(((((((((((((((locked2 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_130 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_131;
// synthesis translate_on
always @(*) begin
	rhs_self21 <= 22'd0;
	case (roundrobin3_grant)
		default: begin
			rhs_self21 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_131 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_132;
// synthesis translate_on
always @(*) begin
	rhs_self22 <= 1'd0;
	case (roundrobin3_grant)
		default: begin
			rhs_self22 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_132 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_133;
// synthesis translate_on
always @(*) begin
	rhs_self23 <= 1'd0;
	case (roundrobin3_grant)
		default: begin
			rhs_self23 <= (((p_cmd_payload_addr[10:7] == 2'd3) & (~(((((((((((((((locked3 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_133 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_134;
// synthesis translate_on
always @(*) begin
	rhs_self24 <= 22'd0;
	case (roundrobin4_grant)
		default: begin
			rhs_self24 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_134 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_135;
// synthesis translate_on
always @(*) begin
	rhs_self25 <= 1'd0;
	case (roundrobin4_grant)
		default: begin
			rhs_self25 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_135 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_136;
// synthesis translate_on
always @(*) begin
	rhs_self26 <= 1'd0;
	case (roundrobin4_grant)
		default: begin
			rhs_self26 <= (((p_cmd_payload_addr[10:7] == 3'd4) & (~(((((((((((((((locked4 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_136 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_137;
// synthesis translate_on
always @(*) begin
	rhs_self27 <= 22'd0;
	case (roundrobin5_grant)
		default: begin
			rhs_self27 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_137 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_138;
// synthesis translate_on
always @(*) begin
	rhs_self28 <= 1'd0;
	case (roundrobin5_grant)
		default: begin
			rhs_self28 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_138 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_139;
// synthesis translate_on
always @(*) begin
	rhs_self29 <= 1'd0;
	case (roundrobin5_grant)
		default: begin
			rhs_self29 <= (((p_cmd_payload_addr[10:7] == 3'd5) & (~(((((((((((((((locked5 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_139 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_140;
// synthesis translate_on
always @(*) begin
	rhs_self30 <= 22'd0;
	case (roundrobin6_grant)
		default: begin
			rhs_self30 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_140 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_141;
// synthesis translate_on
always @(*) begin
	rhs_self31 <= 1'd0;
	case (roundrobin6_grant)
		default: begin
			rhs_self31 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_141 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_142;
// synthesis translate_on
always @(*) begin
	rhs_self32 <= 1'd0;
	case (roundrobin6_grant)
		default: begin
			rhs_self32 <= (((p_cmd_payload_addr[10:7] == 3'd6) & (~(((((((((((((((locked6 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_142 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_143;
// synthesis translate_on
always @(*) begin
	rhs_self33 <= 22'd0;
	case (roundrobin7_grant)
		default: begin
			rhs_self33 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_143 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_144;
// synthesis translate_on
always @(*) begin
	rhs_self34 <= 1'd0;
	case (roundrobin7_grant)
		default: begin
			rhs_self34 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_144 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_145;
// synthesis translate_on
always @(*) begin
	rhs_self35 <= 1'd0;
	case (roundrobin7_grant)
		default: begin
			rhs_self35 <= (((p_cmd_payload_addr[10:7] == 3'd7) & (~(((((((((((((((locked7 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_145 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_146;
// synthesis translate_on
always @(*) begin
	rhs_self36 <= 22'd0;
	case (roundrobin8_grant)
		default: begin
			rhs_self36 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_146 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_147;
// synthesis translate_on
always @(*) begin
	rhs_self37 <= 1'd0;
	case (roundrobin8_grant)
		default: begin
			rhs_self37 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_147 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_148;
// synthesis translate_on
always @(*) begin
	rhs_self38 <= 1'd0;
	case (roundrobin8_grant)
		default: begin
			rhs_self38 <= (((p_cmd_payload_addr[10:7] == 4'd8) & (~(((((((((((((((locked8 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_148 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_149;
// synthesis translate_on
always @(*) begin
	rhs_self39 <= 22'd0;
	case (roundrobin9_grant)
		default: begin
			rhs_self39 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_149 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_150;
// synthesis translate_on
always @(*) begin
	rhs_self40 <= 1'd0;
	case (roundrobin9_grant)
		default: begin
			rhs_self40 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_150 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_151;
// synthesis translate_on
always @(*) begin
	rhs_self41 <= 1'd0;
	case (roundrobin9_grant)
		default: begin
			rhs_self41 <= (((p_cmd_payload_addr[10:7] == 4'd9) & (~(((((((((((((((locked9 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_151 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_152;
// synthesis translate_on
always @(*) begin
	rhs_self42 <= 22'd0;
	case (roundrobin10_grant)
		default: begin
			rhs_self42 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_152 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_153;
// synthesis translate_on
always @(*) begin
	rhs_self43 <= 1'd0;
	case (roundrobin10_grant)
		default: begin
			rhs_self43 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_153 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_154;
// synthesis translate_on
always @(*) begin
	rhs_self44 <= 1'd0;
	case (roundrobin10_grant)
		default: begin
			rhs_self44 <= (((p_cmd_payload_addr[10:7] == 4'd10) & (~(((((((((((((((locked10 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_154 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_155;
// synthesis translate_on
always @(*) begin
	rhs_self45 <= 22'd0;
	case (roundrobin11_grant)
		default: begin
			rhs_self45 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_155 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_156;
// synthesis translate_on
always @(*) begin
	rhs_self46 <= 1'd0;
	case (roundrobin11_grant)
		default: begin
			rhs_self46 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_156 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_157;
// synthesis translate_on
always @(*) begin
	rhs_self47 <= 1'd0;
	case (roundrobin11_grant)
		default: begin
			rhs_self47 <= (((p_cmd_payload_addr[10:7] == 4'd11) & (~(((((((((((((((locked11 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_157 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_158;
// synthesis translate_on
always @(*) begin
	rhs_self48 <= 22'd0;
	case (roundrobin12_grant)
		default: begin
			rhs_self48 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_158 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_159;
// synthesis translate_on
always @(*) begin
	rhs_self49 <= 1'd0;
	case (roundrobin12_grant)
		default: begin
			rhs_self49 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_159 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_160;
// synthesis translate_on
always @(*) begin
	rhs_self50 <= 1'd0;
	case (roundrobin12_grant)
		default: begin
			rhs_self50 <= (((p_cmd_payload_addr[10:7] == 4'd12) & (~(((((((((((((((locked12 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_160 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_161;
// synthesis translate_on
always @(*) begin
	rhs_self51 <= 22'd0;
	case (roundrobin13_grant)
		default: begin
			rhs_self51 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_161 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_162;
// synthesis translate_on
always @(*) begin
	rhs_self52 <= 1'd0;
	case (roundrobin13_grant)
		default: begin
			rhs_self52 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_162 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_163;
// synthesis translate_on
always @(*) begin
	rhs_self53 <= 1'd0;
	case (roundrobin13_grant)
		default: begin
			rhs_self53 <= (((p_cmd_payload_addr[10:7] == 4'd13) & (~(((((((((((((((locked13 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_163 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_164;
// synthesis translate_on
always @(*) begin
	rhs_self54 <= 22'd0;
	case (roundrobin14_grant)
		default: begin
			rhs_self54 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_164 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_165;
// synthesis translate_on
always @(*) begin
	rhs_self55 <= 1'd0;
	case (roundrobin14_grant)
		default: begin
			rhs_self55 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_165 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_166;
// synthesis translate_on
always @(*) begin
	rhs_self56 <= 1'd0;
	case (roundrobin14_grant)
		default: begin
			rhs_self56 <= (((p_cmd_payload_addr[10:7] == 4'd14) & (~(((((((((((((((locked14 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank15_lock & (roundrobin15_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_166 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_167;
// synthesis translate_on
always @(*) begin
	rhs_self57 <= 22'd0;
	case (roundrobin15_grant)
		default: begin
			rhs_self57 <= {p_cmd_payload_addr[25:11], p_cmd_payload_addr[6:0]};
		end
	endcase
// synthesis translate_off
	dummy_d_167 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_168;
// synthesis translate_on
always @(*) begin
	rhs_self58 <= 1'd0;
	case (roundrobin15_grant)
		default: begin
			rhs_self58 <= p_cmd_payload_we;
		end
	endcase
// synthesis translate_off
	dummy_d_168 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_169;
// synthesis translate_on
always @(*) begin
	rhs_self59 <= 1'd0;
	case (roundrobin15_grant)
		default: begin
			rhs_self59 <= (((p_cmd_payload_addr[10:7] == 4'd15) & (~(((((((((((((((locked15 | (ctrl_interface_bank0_lock & (roundrobin0_grant == 1'd0))) | (ctrl_interface_bank1_lock & (roundrobin1_grant == 1'd0))) | (ctrl_interface_bank2_lock & (roundrobin2_grant == 1'd0))) | (ctrl_interface_bank3_lock & (roundrobin3_grant == 1'd0))) | (ctrl_interface_bank4_lock & (roundrobin4_grant == 1'd0))) | (ctrl_interface_bank5_lock & (roundrobin5_grant == 1'd0))) | (ctrl_interface_bank6_lock & (roundrobin6_grant == 1'd0))) | (ctrl_interface_bank7_lock & (roundrobin7_grant == 1'd0))) | (ctrl_interface_bank8_lock & (roundrobin8_grant == 1'd0))) | (ctrl_interface_bank9_lock & (roundrobin9_grant == 1'd0))) | (ctrl_interface_bank10_lock & (roundrobin10_grant == 1'd0))) | (ctrl_interface_bank11_lock & (roundrobin11_grant == 1'd0))) | (ctrl_interface_bank12_lock & (roundrobin12_grant == 1'd0))) | (ctrl_interface_bank13_lock & (roundrobin13_grant == 1'd0))) | (ctrl_interface_bank14_lock & (roundrobin14_grant == 1'd0))))) & p_cmd_valid);
		end
	endcase
// synthesis translate_off
	dummy_d_169 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_170;
// synthesis translate_on
always @(*) begin
	self0 <= 4'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self0 <= ctrl_nop_ba[3:0];
		end
		1'd1: begin
			self0 <= ctrl_choose_cmd_cmd_payload_ba[3:0];
		end
		2'd2: begin
			self0 <= ctrl_choose_req_cmd_payload_ba[3:0];
		end
		default: begin
			self0 <= ctrl_cmd_payload_ba[3:0];
		end
	endcase
// synthesis translate_off
	dummy_d_170 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_171;
// synthesis translate_on
always @(*) begin
	self1 <= 15'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self1 <= ctrl_nop_a;
		end
		1'd1: begin
			self1 <= ctrl_choose_cmd_cmd_payload_a;
		end
		2'd2: begin
			self1 <= ctrl_choose_req_cmd_payload_a;
		end
		default: begin
			self1 <= ctrl_cmd_payload_a;
		end
	endcase
// synthesis translate_off
	dummy_d_171 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_172;
// synthesis translate_on
always @(*) begin
	self2 <= 1'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self2 <= 1'd0;
		end
		1'd1: begin
			self2 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_cas);
		end
		2'd2: begin
			self2 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_cas);
		end
		default: begin
			self2 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_cas);
		end
	endcase
// synthesis translate_off
	dummy_d_172 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_173;
// synthesis translate_on
always @(*) begin
	self3 <= 1'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self3 <= 1'd0;
		end
		1'd1: begin
			self3 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_ras);
		end
		2'd2: begin
			self3 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_ras);
		end
		default: begin
			self3 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_ras);
		end
	endcase
// synthesis translate_off
	dummy_d_173 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_174;
// synthesis translate_on
always @(*) begin
	self4 <= 1'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self4 <= 1'd0;
		end
		1'd1: begin
			self4 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_we);
		end
		2'd2: begin
			self4 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_we);
		end
		default: begin
			self4 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_we);
		end
	endcase
// synthesis translate_off
	dummy_d_174 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_175;
// synthesis translate_on
always @(*) begin
	self5 <= 1'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self5 <= 1'd0;
		end
		1'd1: begin
			self5 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_read);
		end
		2'd2: begin
			self5 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_read);
		end
		default: begin
			self5 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_read);
		end
	endcase
// synthesis translate_off
	dummy_d_175 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_176;
// synthesis translate_on
always @(*) begin
	self6 <= 1'd0;
	case (ctrl_steerer_sel0)
		1'd0: begin
			self6 <= 1'd0;
		end
		1'd1: begin
			self6 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_write);
		end
		2'd2: begin
			self6 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_write);
		end
		default: begin
			self6 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_write);
		end
	endcase
// synthesis translate_off
	dummy_d_176 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_177;
// synthesis translate_on
always @(*) begin
	self7 <= 4'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self7 <= ctrl_nop_ba[3:0];
		end
		1'd1: begin
			self7 <= ctrl_choose_cmd_cmd_payload_ba[3:0];
		end
		2'd2: begin
			self7 <= ctrl_choose_req_cmd_payload_ba[3:0];
		end
		default: begin
			self7 <= ctrl_cmd_payload_ba[3:0];
		end
	endcase
// synthesis translate_off
	dummy_d_177 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_178;
// synthesis translate_on
always @(*) begin
	self8 <= 15'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self8 <= ctrl_nop_a;
		end
		1'd1: begin
			self8 <= ctrl_choose_cmd_cmd_payload_a;
		end
		2'd2: begin
			self8 <= ctrl_choose_req_cmd_payload_a;
		end
		default: begin
			self8 <= ctrl_cmd_payload_a;
		end
	endcase
// synthesis translate_off
	dummy_d_178 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_179;
// synthesis translate_on
always @(*) begin
	self9 <= 1'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self9 <= 1'd0;
		end
		1'd1: begin
			self9 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_cas);
		end
		2'd2: begin
			self9 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_cas);
		end
		default: begin
			self9 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_cas);
		end
	endcase
// synthesis translate_off
	dummy_d_179 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_180;
// synthesis translate_on
always @(*) begin
	self10 <= 1'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self10 <= 1'd0;
		end
		1'd1: begin
			self10 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_ras);
		end
		2'd2: begin
			self10 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_ras);
		end
		default: begin
			self10 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_ras);
		end
	endcase
// synthesis translate_off
	dummy_d_180 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_181;
// synthesis translate_on
always @(*) begin
	self11 <= 1'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self11 <= 1'd0;
		end
		1'd1: begin
			self11 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_we);
		end
		2'd2: begin
			self11 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_we);
		end
		default: begin
			self11 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_we);
		end
	endcase
// synthesis translate_off
	dummy_d_181 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_182;
// synthesis translate_on
always @(*) begin
	self12 <= 1'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self12 <= 1'd0;
		end
		1'd1: begin
			self12 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_read);
		end
		2'd2: begin
			self12 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_read);
		end
		default: begin
			self12 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_read);
		end
	endcase
// synthesis translate_off
	dummy_d_182 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_183;
// synthesis translate_on
always @(*) begin
	self13 <= 1'd0;
	case (ctrl_steerer_sel1)
		1'd0: begin
			self13 <= 1'd0;
		end
		1'd1: begin
			self13 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_write);
		end
		2'd2: begin
			self13 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_write);
		end
		default: begin
			self13 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_write);
		end
	endcase
// synthesis translate_off
	dummy_d_183 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_184;
// synthesis translate_on
always @(*) begin
	self14 <= 4'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self14 <= ctrl_nop_ba[3:0];
		end
		1'd1: begin
			self14 <= ctrl_choose_cmd_cmd_payload_ba[3:0];
		end
		2'd2: begin
			self14 <= ctrl_choose_req_cmd_payload_ba[3:0];
		end
		default: begin
			self14 <= ctrl_cmd_payload_ba[3:0];
		end
	endcase
// synthesis translate_off
	dummy_d_184 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_185;
// synthesis translate_on
always @(*) begin
	self15 <= 15'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self15 <= ctrl_nop_a;
		end
		1'd1: begin
			self15 <= ctrl_choose_cmd_cmd_payload_a;
		end
		2'd2: begin
			self15 <= ctrl_choose_req_cmd_payload_a;
		end
		default: begin
			self15 <= ctrl_cmd_payload_a;
		end
	endcase
// synthesis translate_off
	dummy_d_185 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_186;
// synthesis translate_on
always @(*) begin
	self16 <= 1'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self16 <= 1'd0;
		end
		1'd1: begin
			self16 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_cas);
		end
		2'd2: begin
			self16 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_cas);
		end
		default: begin
			self16 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_cas);
		end
	endcase
// synthesis translate_off
	dummy_d_186 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_187;
// synthesis translate_on
always @(*) begin
	self17 <= 1'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self17 <= 1'd0;
		end
		1'd1: begin
			self17 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_ras);
		end
		2'd2: begin
			self17 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_ras);
		end
		default: begin
			self17 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_ras);
		end
	endcase
// synthesis translate_off
	dummy_d_187 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_188;
// synthesis translate_on
always @(*) begin
	self18 <= 1'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self18 <= 1'd0;
		end
		1'd1: begin
			self18 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_we);
		end
		2'd2: begin
			self18 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_we);
		end
		default: begin
			self18 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_we);
		end
	endcase
// synthesis translate_off
	dummy_d_188 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_189;
// synthesis translate_on
always @(*) begin
	self19 <= 1'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self19 <= 1'd0;
		end
		1'd1: begin
			self19 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_read);
		end
		2'd2: begin
			self19 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_read);
		end
		default: begin
			self19 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_read);
		end
	endcase
// synthesis translate_off
	dummy_d_189 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_190;
// synthesis translate_on
always @(*) begin
	self20 <= 1'd0;
	case (ctrl_steerer_sel2)
		1'd0: begin
			self20 <= 1'd0;
		end
		1'd1: begin
			self20 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_write);
		end
		2'd2: begin
			self20 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_write);
		end
		default: begin
			self20 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_write);
		end
	endcase
// synthesis translate_off
	dummy_d_190 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_191;
// synthesis translate_on
always @(*) begin
	self21 <= 4'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self21 <= ctrl_nop_ba[3:0];
		end
		1'd1: begin
			self21 <= ctrl_choose_cmd_cmd_payload_ba[3:0];
		end
		2'd2: begin
			self21 <= ctrl_choose_req_cmd_payload_ba[3:0];
		end
		default: begin
			self21 <= ctrl_cmd_payload_ba[3:0];
		end
	endcase
// synthesis translate_off
	dummy_d_191 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_192;
// synthesis translate_on
always @(*) begin
	self22 <= 15'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self22 <= ctrl_nop_a;
		end
		1'd1: begin
			self22 <= ctrl_choose_cmd_cmd_payload_a;
		end
		2'd2: begin
			self22 <= ctrl_choose_req_cmd_payload_a;
		end
		default: begin
			self22 <= ctrl_cmd_payload_a;
		end
	endcase
// synthesis translate_off
	dummy_d_192 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_193;
// synthesis translate_on
always @(*) begin
	self23 <= 1'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self23 <= 1'd0;
		end
		1'd1: begin
			self23 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_cas);
		end
		2'd2: begin
			self23 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_cas);
		end
		default: begin
			self23 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_cas);
		end
	endcase
// synthesis translate_off
	dummy_d_193 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_194;
// synthesis translate_on
always @(*) begin
	self24 <= 1'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self24 <= 1'd0;
		end
		1'd1: begin
			self24 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_ras);
		end
		2'd2: begin
			self24 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_ras);
		end
		default: begin
			self24 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_ras);
		end
	endcase
// synthesis translate_off
	dummy_d_194 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_195;
// synthesis translate_on
always @(*) begin
	self25 <= 1'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self25 <= 1'd0;
		end
		1'd1: begin
			self25 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_we);
		end
		2'd2: begin
			self25 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_we);
		end
		default: begin
			self25 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_we);
		end
	endcase
// synthesis translate_off
	dummy_d_195 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_196;
// synthesis translate_on
always @(*) begin
	self26 <= 1'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self26 <= 1'd0;
		end
		1'd1: begin
			self26 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_read);
		end
		2'd2: begin
			self26 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_read);
		end
		default: begin
			self26 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_read);
		end
	endcase
// synthesis translate_off
	dummy_d_196 <= dummy_s;
// synthesis translate_on
end

// synthesis translate_off
reg dummy_d_197;
// synthesis translate_on
always @(*) begin
	self27 <= 1'd0;
	case (ctrl_steerer_sel3)
		1'd0: begin
			self27 <= 1'd0;
		end
		1'd1: begin
			self27 <= ((ctrl_choose_cmd_cmd_valid & ctrl_choose_cmd_cmd_ready) & ctrl_choose_cmd_cmd_payload_is_write);
		end
		2'd2: begin
			self27 <= ((ctrl_choose_req_cmd_valid & ctrl_choose_req_cmd_ready) & ctrl_choose_req_cmd_payload_is_write);
		end
		default: begin
			self27 <= ((ctrl_cmd_valid & ctrl_cmd_ready) & ctrl_cmd_payload_is_write);
		end
	endcase
// synthesis translate_off
	dummy_d_197 <= dummy_s;
// synthesis translate_on
end

always @(posedge sys_clk) begin
	if (ctrl_zqcs_timer_done0) begin
		ctrl_wants_zqcs <= 1'd1;
	end else begin
		if (ctrl_zqcs_executer_start) begin
			ctrl_wants_zqcs <= 1'd0;
		end
	end
	if ((ctrl_timer_wait & (~ctrl_timer_done0))) begin
		ctrl_timer_count1 <= (ctrl_timer_count1 - 1'd1);
	end else begin
		ctrl_timer_count1 <= 11'd1562;
	end
	ctrl_postponer_req_o <= 1'd0;
	if (ctrl_postponer_req_i) begin
		ctrl_postponer_count <= (ctrl_postponer_count - 1'd1);
		if ((ctrl_postponer_count == 1'd0)) begin
			ctrl_postponer_count <= 1'd0;
			ctrl_postponer_req_o <= 1'd1;
		end
	end
	if (ctrl_sequencer_start0) begin
		ctrl_sequencer_count <= 1'd0;
	end else begin
		if (ctrl_sequencer_done1) begin
			if ((ctrl_sequencer_count != 1'd0)) begin
				ctrl_sequencer_count <= (ctrl_sequencer_count - 1'd1);
			end
		end
	end
	ctrl_cmd_payload_a <= 1'd0;
	ctrl_cmd_payload_ba <= 1'd0;
	ctrl_cmd_payload_cas <= 1'd0;
	ctrl_cmd_payload_ras <= 1'd0;
	ctrl_cmd_payload_we <= 1'd0;
	ctrl_sequencer_done1 <= 1'd0;
	if ((ctrl_sequencer_start1 & (ctrl_sequencer_trigger == 1'd0))) begin
		ctrl_cmd_payload_a <= 11'd1024;
		ctrl_cmd_payload_ba <= 1'd0;
		ctrl_cmd_payload_cas <= 1'd0;
		ctrl_cmd_payload_ras <= 1'd1;
		ctrl_cmd_payload_we <= 1'd1;
	end
	if ((ctrl_sequencer_trigger == 3'd4)) begin
		ctrl_cmd_payload_a <= 11'd1024;
		ctrl_cmd_payload_ba <= 1'd0;
		ctrl_cmd_payload_cas <= 1'd1;
		ctrl_cmd_payload_ras <= 1'd1;
		ctrl_cmd_payload_we <= 1'd0;
	end
	if ((ctrl_sequencer_trigger == 7'd75)) begin
		ctrl_cmd_payload_a <= 1'd0;
		ctrl_cmd_payload_ba <= 1'd0;
		ctrl_cmd_payload_cas <= 1'd0;
		ctrl_cmd_payload_ras <= 1'd0;
		ctrl_cmd_payload_we <= 1'd0;
		ctrl_sequencer_done1 <= 1'd1;
	end
	if ((ctrl_sequencer_trigger == 7'd75)) begin
		ctrl_sequencer_trigger <= 1'd0;
	end else begin
		if ((ctrl_sequencer_trigger != 1'd0)) begin
			ctrl_sequencer_trigger <= (ctrl_sequencer_trigger + 1'd1);
		end else begin
			if (ctrl_sequencer_start1) begin
				ctrl_sequencer_trigger <= 1'd1;
			end
		end
	end
	if ((ctrl_zqcs_timer_wait & (~ctrl_zqcs_timer_done0))) begin
		ctrl_zqcs_timer_count1 <= (ctrl_zqcs_timer_count1 - 1'd1);
	end else begin
		ctrl_zqcs_timer_count1 <= 28'd199999999;
	end
	ctrl_zqcs_executer_done <= 1'd0;
	if ((ctrl_zqcs_executer_start & (ctrl_zqcs_executer_trigger == 1'd0))) begin
		ctrl_cmd_payload_a <= 11'd1024;
		ctrl_cmd_payload_ba <= 1'd0;
		ctrl_cmd_payload_cas <= 1'd0;
		ctrl_cmd_payload_ras <= 1'd1;
		ctrl_cmd_payload_we <= 1'd1;
	end
	if ((ctrl_zqcs_executer_trigger == 3'd4)) begin
		ctrl_cmd_payload_a <= 1'd0;
		ctrl_cmd_payload_ba <= 1'd0;
		ctrl_cmd_payload_cas <= 1'd0;
		ctrl_cmd_payload_ras <= 1'd0;
		ctrl_cmd_payload_we <= 1'd1;
	end
	if ((ctrl_zqcs_executer_trigger == 6'd36)) begin
		ctrl_cmd_payload_a <= 1'd0;
		ctrl_cmd_payload_ba <= 1'd0;
		ctrl_cmd_payload_cas <= 1'd0;
		ctrl_cmd_payload_ras <= 1'd0;
		ctrl_cmd_payload_we <= 1'd0;
		ctrl_zqcs_executer_done <= 1'd1;
	end
	if ((ctrl_zqcs_executer_trigger == 6'd36)) begin
		ctrl_zqcs_executer_trigger <= 1'd0;
	end else begin
		if ((ctrl_zqcs_executer_trigger != 1'd0)) begin
			ctrl_zqcs_executer_trigger <= (ctrl_zqcs_executer_trigger + 1'd1);
		end else begin
			if (ctrl_zqcs_executer_start) begin
				ctrl_zqcs_executer_trigger <= 1'd1;
			end
		end
	end
	refresher_state <= refresher_next_state;
	if (ctrl_bankmachine0_row_close) begin
		ctrl_bankmachine0_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine0_row_open) begin
			ctrl_bankmachine0_row_opened <= 1'd1;
			ctrl_bankmachine0_row <= ctrl_bankmachine0_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine0_syncfifo0_we & ctrl_bankmachine0_syncfifo0_writable) & (~ctrl_bankmachine0_replace))) begin
		ctrl_bankmachine0_produce <= (ctrl_bankmachine0_produce + 1'd1);
	end
	if (ctrl_bankmachine0_do_read) begin
		ctrl_bankmachine0_consume <= (ctrl_bankmachine0_consume + 1'd1);
	end
	if (((ctrl_bankmachine0_syncfifo0_we & ctrl_bankmachine0_syncfifo0_writable) & (~ctrl_bankmachine0_replace))) begin
		if ((~ctrl_bankmachine0_do_read)) begin
			ctrl_bankmachine0_level <= (ctrl_bankmachine0_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine0_do_read) begin
			ctrl_bankmachine0_level <= (ctrl_bankmachine0_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine0_pipe_valid_source_valid) | ctrl_bankmachine0_pipe_valid_source_ready)) begin
		ctrl_bankmachine0_pipe_valid_source_valid <= ctrl_bankmachine0_pipe_valid_sink_valid;
		ctrl_bankmachine0_pipe_valid_source_first <= ctrl_bankmachine0_pipe_valid_sink_first;
		ctrl_bankmachine0_pipe_valid_source_last <= ctrl_bankmachine0_pipe_valid_sink_last;
		ctrl_bankmachine0_pipe_valid_source_payload_we <= ctrl_bankmachine0_pipe_valid_sink_payload_we;
		ctrl_bankmachine0_pipe_valid_source_payload_addr <= ctrl_bankmachine0_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine0_twtpcon_valid) begin
		ctrl_bankmachine0_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine0_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine0_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine0_twtpcon_ready)) begin
			ctrl_bankmachine0_twtpcon_count <= (ctrl_bankmachine0_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine0_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine0_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine0_trccon_valid) begin
		ctrl_bankmachine0_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine0_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine0_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine0_trccon_ready)) begin
			ctrl_bankmachine0_trccon_count <= (ctrl_bankmachine0_trccon_count - 1'd1);
			if ((ctrl_bankmachine0_trccon_count == 1'd1)) begin
				ctrl_bankmachine0_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine0_trascon_valid) begin
		ctrl_bankmachine0_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine0_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine0_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine0_trascon_ready)) begin
			ctrl_bankmachine0_trascon_count <= (ctrl_bankmachine0_trascon_count - 1'd1);
			if ((ctrl_bankmachine0_trascon_count == 1'd1)) begin
				ctrl_bankmachine0_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine0_trtpcon_valid) begin
		ctrl_bankmachine0_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine0_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine0_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine0_trtpcon_ready)) begin
			ctrl_bankmachine0_trtpcon_count <= (ctrl_bankmachine0_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine0_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine0_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine0_state <= bankmachine0_next_state;
	if (ctrl_bankmachine1_row_close) begin
		ctrl_bankmachine1_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine1_row_open) begin
			ctrl_bankmachine1_row_opened <= 1'd1;
			ctrl_bankmachine1_row <= ctrl_bankmachine1_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine1_syncfifo1_we & ctrl_bankmachine1_syncfifo1_writable) & (~ctrl_bankmachine1_replace))) begin
		ctrl_bankmachine1_produce <= (ctrl_bankmachine1_produce + 1'd1);
	end
	if (ctrl_bankmachine1_do_read) begin
		ctrl_bankmachine1_consume <= (ctrl_bankmachine1_consume + 1'd1);
	end
	if (((ctrl_bankmachine1_syncfifo1_we & ctrl_bankmachine1_syncfifo1_writable) & (~ctrl_bankmachine1_replace))) begin
		if ((~ctrl_bankmachine1_do_read)) begin
			ctrl_bankmachine1_level <= (ctrl_bankmachine1_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine1_do_read) begin
			ctrl_bankmachine1_level <= (ctrl_bankmachine1_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine1_pipe_valid_source_valid) | ctrl_bankmachine1_pipe_valid_source_ready)) begin
		ctrl_bankmachine1_pipe_valid_source_valid <= ctrl_bankmachine1_pipe_valid_sink_valid;
		ctrl_bankmachine1_pipe_valid_source_first <= ctrl_bankmachine1_pipe_valid_sink_first;
		ctrl_bankmachine1_pipe_valid_source_last <= ctrl_bankmachine1_pipe_valid_sink_last;
		ctrl_bankmachine1_pipe_valid_source_payload_we <= ctrl_bankmachine1_pipe_valid_sink_payload_we;
		ctrl_bankmachine1_pipe_valid_source_payload_addr <= ctrl_bankmachine1_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine1_twtpcon_valid) begin
		ctrl_bankmachine1_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine1_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine1_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine1_twtpcon_ready)) begin
			ctrl_bankmachine1_twtpcon_count <= (ctrl_bankmachine1_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine1_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine1_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine1_trccon_valid) begin
		ctrl_bankmachine1_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine1_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine1_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine1_trccon_ready)) begin
			ctrl_bankmachine1_trccon_count <= (ctrl_bankmachine1_trccon_count - 1'd1);
			if ((ctrl_bankmachine1_trccon_count == 1'd1)) begin
				ctrl_bankmachine1_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine1_trascon_valid) begin
		ctrl_bankmachine1_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine1_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine1_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine1_trascon_ready)) begin
			ctrl_bankmachine1_trascon_count <= (ctrl_bankmachine1_trascon_count - 1'd1);
			if ((ctrl_bankmachine1_trascon_count == 1'd1)) begin
				ctrl_bankmachine1_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine1_trtpcon_valid) begin
		ctrl_bankmachine1_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine1_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine1_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine1_trtpcon_ready)) begin
			ctrl_bankmachine1_trtpcon_count <= (ctrl_bankmachine1_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine1_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine1_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine1_state <= bankmachine1_next_state;
	if (ctrl_bankmachine2_row_close) begin
		ctrl_bankmachine2_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine2_row_open) begin
			ctrl_bankmachine2_row_opened <= 1'd1;
			ctrl_bankmachine2_row <= ctrl_bankmachine2_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine2_syncfifo2_we & ctrl_bankmachine2_syncfifo2_writable) & (~ctrl_bankmachine2_replace))) begin
		ctrl_bankmachine2_produce <= (ctrl_bankmachine2_produce + 1'd1);
	end
	if (ctrl_bankmachine2_do_read) begin
		ctrl_bankmachine2_consume <= (ctrl_bankmachine2_consume + 1'd1);
	end
	if (((ctrl_bankmachine2_syncfifo2_we & ctrl_bankmachine2_syncfifo2_writable) & (~ctrl_bankmachine2_replace))) begin
		if ((~ctrl_bankmachine2_do_read)) begin
			ctrl_bankmachine2_level <= (ctrl_bankmachine2_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine2_do_read) begin
			ctrl_bankmachine2_level <= (ctrl_bankmachine2_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine2_pipe_valid_source_valid) | ctrl_bankmachine2_pipe_valid_source_ready)) begin
		ctrl_bankmachine2_pipe_valid_source_valid <= ctrl_bankmachine2_pipe_valid_sink_valid;
		ctrl_bankmachine2_pipe_valid_source_first <= ctrl_bankmachine2_pipe_valid_sink_first;
		ctrl_bankmachine2_pipe_valid_source_last <= ctrl_bankmachine2_pipe_valid_sink_last;
		ctrl_bankmachine2_pipe_valid_source_payload_we <= ctrl_bankmachine2_pipe_valid_sink_payload_we;
		ctrl_bankmachine2_pipe_valid_source_payload_addr <= ctrl_bankmachine2_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine2_twtpcon_valid) begin
		ctrl_bankmachine2_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine2_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine2_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine2_twtpcon_ready)) begin
			ctrl_bankmachine2_twtpcon_count <= (ctrl_bankmachine2_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine2_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine2_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine2_trccon_valid) begin
		ctrl_bankmachine2_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine2_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine2_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine2_trccon_ready)) begin
			ctrl_bankmachine2_trccon_count <= (ctrl_bankmachine2_trccon_count - 1'd1);
			if ((ctrl_bankmachine2_trccon_count == 1'd1)) begin
				ctrl_bankmachine2_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine2_trascon_valid) begin
		ctrl_bankmachine2_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine2_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine2_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine2_trascon_ready)) begin
			ctrl_bankmachine2_trascon_count <= (ctrl_bankmachine2_trascon_count - 1'd1);
			if ((ctrl_bankmachine2_trascon_count == 1'd1)) begin
				ctrl_bankmachine2_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine2_trtpcon_valid) begin
		ctrl_bankmachine2_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine2_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine2_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine2_trtpcon_ready)) begin
			ctrl_bankmachine2_trtpcon_count <= (ctrl_bankmachine2_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine2_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine2_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine2_state <= bankmachine2_next_state;
	if (ctrl_bankmachine3_row_close) begin
		ctrl_bankmachine3_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine3_row_open) begin
			ctrl_bankmachine3_row_opened <= 1'd1;
			ctrl_bankmachine3_row <= ctrl_bankmachine3_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine3_syncfifo3_we & ctrl_bankmachine3_syncfifo3_writable) & (~ctrl_bankmachine3_replace))) begin
		ctrl_bankmachine3_produce <= (ctrl_bankmachine3_produce + 1'd1);
	end
	if (ctrl_bankmachine3_do_read) begin
		ctrl_bankmachine3_consume <= (ctrl_bankmachine3_consume + 1'd1);
	end
	if (((ctrl_bankmachine3_syncfifo3_we & ctrl_bankmachine3_syncfifo3_writable) & (~ctrl_bankmachine3_replace))) begin
		if ((~ctrl_bankmachine3_do_read)) begin
			ctrl_bankmachine3_level <= (ctrl_bankmachine3_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine3_do_read) begin
			ctrl_bankmachine3_level <= (ctrl_bankmachine3_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine3_pipe_valid_source_valid) | ctrl_bankmachine3_pipe_valid_source_ready)) begin
		ctrl_bankmachine3_pipe_valid_source_valid <= ctrl_bankmachine3_pipe_valid_sink_valid;
		ctrl_bankmachine3_pipe_valid_source_first <= ctrl_bankmachine3_pipe_valid_sink_first;
		ctrl_bankmachine3_pipe_valid_source_last <= ctrl_bankmachine3_pipe_valid_sink_last;
		ctrl_bankmachine3_pipe_valid_source_payload_we <= ctrl_bankmachine3_pipe_valid_sink_payload_we;
		ctrl_bankmachine3_pipe_valid_source_payload_addr <= ctrl_bankmachine3_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine3_twtpcon_valid) begin
		ctrl_bankmachine3_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine3_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine3_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine3_twtpcon_ready)) begin
			ctrl_bankmachine3_twtpcon_count <= (ctrl_bankmachine3_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine3_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine3_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine3_trccon_valid) begin
		ctrl_bankmachine3_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine3_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine3_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine3_trccon_ready)) begin
			ctrl_bankmachine3_trccon_count <= (ctrl_bankmachine3_trccon_count - 1'd1);
			if ((ctrl_bankmachine3_trccon_count == 1'd1)) begin
				ctrl_bankmachine3_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine3_trascon_valid) begin
		ctrl_bankmachine3_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine3_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine3_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine3_trascon_ready)) begin
			ctrl_bankmachine3_trascon_count <= (ctrl_bankmachine3_trascon_count - 1'd1);
			if ((ctrl_bankmachine3_trascon_count == 1'd1)) begin
				ctrl_bankmachine3_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine3_trtpcon_valid) begin
		ctrl_bankmachine3_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine3_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine3_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine3_trtpcon_ready)) begin
			ctrl_bankmachine3_trtpcon_count <= (ctrl_bankmachine3_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine3_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine3_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine3_state <= bankmachine3_next_state;
	if (ctrl_bankmachine4_row_close) begin
		ctrl_bankmachine4_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine4_row_open) begin
			ctrl_bankmachine4_row_opened <= 1'd1;
			ctrl_bankmachine4_row <= ctrl_bankmachine4_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine4_syncfifo4_we & ctrl_bankmachine4_syncfifo4_writable) & (~ctrl_bankmachine4_replace))) begin
		ctrl_bankmachine4_produce <= (ctrl_bankmachine4_produce + 1'd1);
	end
	if (ctrl_bankmachine4_do_read) begin
		ctrl_bankmachine4_consume <= (ctrl_bankmachine4_consume + 1'd1);
	end
	if (((ctrl_bankmachine4_syncfifo4_we & ctrl_bankmachine4_syncfifo4_writable) & (~ctrl_bankmachine4_replace))) begin
		if ((~ctrl_bankmachine4_do_read)) begin
			ctrl_bankmachine4_level <= (ctrl_bankmachine4_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine4_do_read) begin
			ctrl_bankmachine4_level <= (ctrl_bankmachine4_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine4_pipe_valid_source_valid) | ctrl_bankmachine4_pipe_valid_source_ready)) begin
		ctrl_bankmachine4_pipe_valid_source_valid <= ctrl_bankmachine4_pipe_valid_sink_valid;
		ctrl_bankmachine4_pipe_valid_source_first <= ctrl_bankmachine4_pipe_valid_sink_first;
		ctrl_bankmachine4_pipe_valid_source_last <= ctrl_bankmachine4_pipe_valid_sink_last;
		ctrl_bankmachine4_pipe_valid_source_payload_we <= ctrl_bankmachine4_pipe_valid_sink_payload_we;
		ctrl_bankmachine4_pipe_valid_source_payload_addr <= ctrl_bankmachine4_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine4_twtpcon_valid) begin
		ctrl_bankmachine4_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine4_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine4_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine4_twtpcon_ready)) begin
			ctrl_bankmachine4_twtpcon_count <= (ctrl_bankmachine4_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine4_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine4_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine4_trccon_valid) begin
		ctrl_bankmachine4_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine4_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine4_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine4_trccon_ready)) begin
			ctrl_bankmachine4_trccon_count <= (ctrl_bankmachine4_trccon_count - 1'd1);
			if ((ctrl_bankmachine4_trccon_count == 1'd1)) begin
				ctrl_bankmachine4_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine4_trascon_valid) begin
		ctrl_bankmachine4_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine4_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine4_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine4_trascon_ready)) begin
			ctrl_bankmachine4_trascon_count <= (ctrl_bankmachine4_trascon_count - 1'd1);
			if ((ctrl_bankmachine4_trascon_count == 1'd1)) begin
				ctrl_bankmachine4_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine4_trtpcon_valid) begin
		ctrl_bankmachine4_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine4_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine4_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine4_trtpcon_ready)) begin
			ctrl_bankmachine4_trtpcon_count <= (ctrl_bankmachine4_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine4_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine4_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine4_state <= bankmachine4_next_state;
	if (ctrl_bankmachine5_row_close) begin
		ctrl_bankmachine5_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine5_row_open) begin
			ctrl_bankmachine5_row_opened <= 1'd1;
			ctrl_bankmachine5_row <= ctrl_bankmachine5_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine5_syncfifo5_we & ctrl_bankmachine5_syncfifo5_writable) & (~ctrl_bankmachine5_replace))) begin
		ctrl_bankmachine5_produce <= (ctrl_bankmachine5_produce + 1'd1);
	end
	if (ctrl_bankmachine5_do_read) begin
		ctrl_bankmachine5_consume <= (ctrl_bankmachine5_consume + 1'd1);
	end
	if (((ctrl_bankmachine5_syncfifo5_we & ctrl_bankmachine5_syncfifo5_writable) & (~ctrl_bankmachine5_replace))) begin
		if ((~ctrl_bankmachine5_do_read)) begin
			ctrl_bankmachine5_level <= (ctrl_bankmachine5_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine5_do_read) begin
			ctrl_bankmachine5_level <= (ctrl_bankmachine5_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine5_pipe_valid_source_valid) | ctrl_bankmachine5_pipe_valid_source_ready)) begin
		ctrl_bankmachine5_pipe_valid_source_valid <= ctrl_bankmachine5_pipe_valid_sink_valid;
		ctrl_bankmachine5_pipe_valid_source_first <= ctrl_bankmachine5_pipe_valid_sink_first;
		ctrl_bankmachine5_pipe_valid_source_last <= ctrl_bankmachine5_pipe_valid_sink_last;
		ctrl_bankmachine5_pipe_valid_source_payload_we <= ctrl_bankmachine5_pipe_valid_sink_payload_we;
		ctrl_bankmachine5_pipe_valid_source_payload_addr <= ctrl_bankmachine5_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine5_twtpcon_valid) begin
		ctrl_bankmachine5_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine5_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine5_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine5_twtpcon_ready)) begin
			ctrl_bankmachine5_twtpcon_count <= (ctrl_bankmachine5_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine5_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine5_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine5_trccon_valid) begin
		ctrl_bankmachine5_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine5_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine5_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine5_trccon_ready)) begin
			ctrl_bankmachine5_trccon_count <= (ctrl_bankmachine5_trccon_count - 1'd1);
			if ((ctrl_bankmachine5_trccon_count == 1'd1)) begin
				ctrl_bankmachine5_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine5_trascon_valid) begin
		ctrl_bankmachine5_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine5_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine5_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine5_trascon_ready)) begin
			ctrl_bankmachine5_trascon_count <= (ctrl_bankmachine5_trascon_count - 1'd1);
			if ((ctrl_bankmachine5_trascon_count == 1'd1)) begin
				ctrl_bankmachine5_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine5_trtpcon_valid) begin
		ctrl_bankmachine5_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine5_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine5_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine5_trtpcon_ready)) begin
			ctrl_bankmachine5_trtpcon_count <= (ctrl_bankmachine5_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine5_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine5_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine5_state <= bankmachine5_next_state;
	if (ctrl_bankmachine6_row_close) begin
		ctrl_bankmachine6_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine6_row_open) begin
			ctrl_bankmachine6_row_opened <= 1'd1;
			ctrl_bankmachine6_row <= ctrl_bankmachine6_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine6_syncfifo6_we & ctrl_bankmachine6_syncfifo6_writable) & (~ctrl_bankmachine6_replace))) begin
		ctrl_bankmachine6_produce <= (ctrl_bankmachine6_produce + 1'd1);
	end
	if (ctrl_bankmachine6_do_read) begin
		ctrl_bankmachine6_consume <= (ctrl_bankmachine6_consume + 1'd1);
	end
	if (((ctrl_bankmachine6_syncfifo6_we & ctrl_bankmachine6_syncfifo6_writable) & (~ctrl_bankmachine6_replace))) begin
		if ((~ctrl_bankmachine6_do_read)) begin
			ctrl_bankmachine6_level <= (ctrl_bankmachine6_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine6_do_read) begin
			ctrl_bankmachine6_level <= (ctrl_bankmachine6_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine6_pipe_valid_source_valid) | ctrl_bankmachine6_pipe_valid_source_ready)) begin
		ctrl_bankmachine6_pipe_valid_source_valid <= ctrl_bankmachine6_pipe_valid_sink_valid;
		ctrl_bankmachine6_pipe_valid_source_first <= ctrl_bankmachine6_pipe_valid_sink_first;
		ctrl_bankmachine6_pipe_valid_source_last <= ctrl_bankmachine6_pipe_valid_sink_last;
		ctrl_bankmachine6_pipe_valid_source_payload_we <= ctrl_bankmachine6_pipe_valid_sink_payload_we;
		ctrl_bankmachine6_pipe_valid_source_payload_addr <= ctrl_bankmachine6_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine6_twtpcon_valid) begin
		ctrl_bankmachine6_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine6_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine6_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine6_twtpcon_ready)) begin
			ctrl_bankmachine6_twtpcon_count <= (ctrl_bankmachine6_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine6_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine6_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine6_trccon_valid) begin
		ctrl_bankmachine6_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine6_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine6_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine6_trccon_ready)) begin
			ctrl_bankmachine6_trccon_count <= (ctrl_bankmachine6_trccon_count - 1'd1);
			if ((ctrl_bankmachine6_trccon_count == 1'd1)) begin
				ctrl_bankmachine6_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine6_trascon_valid) begin
		ctrl_bankmachine6_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine6_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine6_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine6_trascon_ready)) begin
			ctrl_bankmachine6_trascon_count <= (ctrl_bankmachine6_trascon_count - 1'd1);
			if ((ctrl_bankmachine6_trascon_count == 1'd1)) begin
				ctrl_bankmachine6_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine6_trtpcon_valid) begin
		ctrl_bankmachine6_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine6_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine6_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine6_trtpcon_ready)) begin
			ctrl_bankmachine6_trtpcon_count <= (ctrl_bankmachine6_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine6_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine6_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine6_state <= bankmachine6_next_state;
	if (ctrl_bankmachine7_row_close) begin
		ctrl_bankmachine7_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine7_row_open) begin
			ctrl_bankmachine7_row_opened <= 1'd1;
			ctrl_bankmachine7_row <= ctrl_bankmachine7_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine7_syncfifo7_we & ctrl_bankmachine7_syncfifo7_writable) & (~ctrl_bankmachine7_replace))) begin
		ctrl_bankmachine7_produce <= (ctrl_bankmachine7_produce + 1'd1);
	end
	if (ctrl_bankmachine7_do_read) begin
		ctrl_bankmachine7_consume <= (ctrl_bankmachine7_consume + 1'd1);
	end
	if (((ctrl_bankmachine7_syncfifo7_we & ctrl_bankmachine7_syncfifo7_writable) & (~ctrl_bankmachine7_replace))) begin
		if ((~ctrl_bankmachine7_do_read)) begin
			ctrl_bankmachine7_level <= (ctrl_bankmachine7_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine7_do_read) begin
			ctrl_bankmachine7_level <= (ctrl_bankmachine7_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine7_pipe_valid_source_valid) | ctrl_bankmachine7_pipe_valid_source_ready)) begin
		ctrl_bankmachine7_pipe_valid_source_valid <= ctrl_bankmachine7_pipe_valid_sink_valid;
		ctrl_bankmachine7_pipe_valid_source_first <= ctrl_bankmachine7_pipe_valid_sink_first;
		ctrl_bankmachine7_pipe_valid_source_last <= ctrl_bankmachine7_pipe_valid_sink_last;
		ctrl_bankmachine7_pipe_valid_source_payload_we <= ctrl_bankmachine7_pipe_valid_sink_payload_we;
		ctrl_bankmachine7_pipe_valid_source_payload_addr <= ctrl_bankmachine7_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine7_twtpcon_valid) begin
		ctrl_bankmachine7_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine7_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine7_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine7_twtpcon_ready)) begin
			ctrl_bankmachine7_twtpcon_count <= (ctrl_bankmachine7_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine7_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine7_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine7_trccon_valid) begin
		ctrl_bankmachine7_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine7_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine7_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine7_trccon_ready)) begin
			ctrl_bankmachine7_trccon_count <= (ctrl_bankmachine7_trccon_count - 1'd1);
			if ((ctrl_bankmachine7_trccon_count == 1'd1)) begin
				ctrl_bankmachine7_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine7_trascon_valid) begin
		ctrl_bankmachine7_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine7_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine7_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine7_trascon_ready)) begin
			ctrl_bankmachine7_trascon_count <= (ctrl_bankmachine7_trascon_count - 1'd1);
			if ((ctrl_bankmachine7_trascon_count == 1'd1)) begin
				ctrl_bankmachine7_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine7_trtpcon_valid) begin
		ctrl_bankmachine7_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine7_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine7_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine7_trtpcon_ready)) begin
			ctrl_bankmachine7_trtpcon_count <= (ctrl_bankmachine7_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine7_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine7_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine7_state <= bankmachine7_next_state;
	if (ctrl_bankmachine8_row_close) begin
		ctrl_bankmachine8_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine8_row_open) begin
			ctrl_bankmachine8_row_opened <= 1'd1;
			ctrl_bankmachine8_row <= ctrl_bankmachine8_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine8_syncfifo8_we & ctrl_bankmachine8_syncfifo8_writable) & (~ctrl_bankmachine8_replace))) begin
		ctrl_bankmachine8_produce <= (ctrl_bankmachine8_produce + 1'd1);
	end
	if (ctrl_bankmachine8_do_read) begin
		ctrl_bankmachine8_consume <= (ctrl_bankmachine8_consume + 1'd1);
	end
	if (((ctrl_bankmachine8_syncfifo8_we & ctrl_bankmachine8_syncfifo8_writable) & (~ctrl_bankmachine8_replace))) begin
		if ((~ctrl_bankmachine8_do_read)) begin
			ctrl_bankmachine8_level <= (ctrl_bankmachine8_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine8_do_read) begin
			ctrl_bankmachine8_level <= (ctrl_bankmachine8_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine8_pipe_valid_source_valid) | ctrl_bankmachine8_pipe_valid_source_ready)) begin
		ctrl_bankmachine8_pipe_valid_source_valid <= ctrl_bankmachine8_pipe_valid_sink_valid;
		ctrl_bankmachine8_pipe_valid_source_first <= ctrl_bankmachine8_pipe_valid_sink_first;
		ctrl_bankmachine8_pipe_valid_source_last <= ctrl_bankmachine8_pipe_valid_sink_last;
		ctrl_bankmachine8_pipe_valid_source_payload_we <= ctrl_bankmachine8_pipe_valid_sink_payload_we;
		ctrl_bankmachine8_pipe_valid_source_payload_addr <= ctrl_bankmachine8_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine8_twtpcon_valid) begin
		ctrl_bankmachine8_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine8_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine8_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine8_twtpcon_ready)) begin
			ctrl_bankmachine8_twtpcon_count <= (ctrl_bankmachine8_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine8_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine8_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine8_trccon_valid) begin
		ctrl_bankmachine8_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine8_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine8_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine8_trccon_ready)) begin
			ctrl_bankmachine8_trccon_count <= (ctrl_bankmachine8_trccon_count - 1'd1);
			if ((ctrl_bankmachine8_trccon_count == 1'd1)) begin
				ctrl_bankmachine8_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine8_trascon_valid) begin
		ctrl_bankmachine8_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine8_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine8_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine8_trascon_ready)) begin
			ctrl_bankmachine8_trascon_count <= (ctrl_bankmachine8_trascon_count - 1'd1);
			if ((ctrl_bankmachine8_trascon_count == 1'd1)) begin
				ctrl_bankmachine8_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine8_trtpcon_valid) begin
		ctrl_bankmachine8_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine8_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine8_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine8_trtpcon_ready)) begin
			ctrl_bankmachine8_trtpcon_count <= (ctrl_bankmachine8_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine8_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine8_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine8_state <= bankmachine8_next_state;
	if (ctrl_bankmachine9_row_close) begin
		ctrl_bankmachine9_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine9_row_open) begin
			ctrl_bankmachine9_row_opened <= 1'd1;
			ctrl_bankmachine9_row <= ctrl_bankmachine9_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine9_syncfifo9_we & ctrl_bankmachine9_syncfifo9_writable) & (~ctrl_bankmachine9_replace))) begin
		ctrl_bankmachine9_produce <= (ctrl_bankmachine9_produce + 1'd1);
	end
	if (ctrl_bankmachine9_do_read) begin
		ctrl_bankmachine9_consume <= (ctrl_bankmachine9_consume + 1'd1);
	end
	if (((ctrl_bankmachine9_syncfifo9_we & ctrl_bankmachine9_syncfifo9_writable) & (~ctrl_bankmachine9_replace))) begin
		if ((~ctrl_bankmachine9_do_read)) begin
			ctrl_bankmachine9_level <= (ctrl_bankmachine9_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine9_do_read) begin
			ctrl_bankmachine9_level <= (ctrl_bankmachine9_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine9_pipe_valid_source_valid) | ctrl_bankmachine9_pipe_valid_source_ready)) begin
		ctrl_bankmachine9_pipe_valid_source_valid <= ctrl_bankmachine9_pipe_valid_sink_valid;
		ctrl_bankmachine9_pipe_valid_source_first <= ctrl_bankmachine9_pipe_valid_sink_first;
		ctrl_bankmachine9_pipe_valid_source_last <= ctrl_bankmachine9_pipe_valid_sink_last;
		ctrl_bankmachine9_pipe_valid_source_payload_we <= ctrl_bankmachine9_pipe_valid_sink_payload_we;
		ctrl_bankmachine9_pipe_valid_source_payload_addr <= ctrl_bankmachine9_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine9_twtpcon_valid) begin
		ctrl_bankmachine9_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine9_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine9_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine9_twtpcon_ready)) begin
			ctrl_bankmachine9_twtpcon_count <= (ctrl_bankmachine9_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine9_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine9_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine9_trccon_valid) begin
		ctrl_bankmachine9_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine9_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine9_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine9_trccon_ready)) begin
			ctrl_bankmachine9_trccon_count <= (ctrl_bankmachine9_trccon_count - 1'd1);
			if ((ctrl_bankmachine9_trccon_count == 1'd1)) begin
				ctrl_bankmachine9_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine9_trascon_valid) begin
		ctrl_bankmachine9_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine9_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine9_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine9_trascon_ready)) begin
			ctrl_bankmachine9_trascon_count <= (ctrl_bankmachine9_trascon_count - 1'd1);
			if ((ctrl_bankmachine9_trascon_count == 1'd1)) begin
				ctrl_bankmachine9_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine9_trtpcon_valid) begin
		ctrl_bankmachine9_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine9_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine9_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine9_trtpcon_ready)) begin
			ctrl_bankmachine9_trtpcon_count <= (ctrl_bankmachine9_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine9_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine9_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine9_state <= bankmachine9_next_state;
	if (ctrl_bankmachine10_row_close) begin
		ctrl_bankmachine10_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine10_row_open) begin
			ctrl_bankmachine10_row_opened <= 1'd1;
			ctrl_bankmachine10_row <= ctrl_bankmachine10_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine10_syncfifo10_we & ctrl_bankmachine10_syncfifo10_writable) & (~ctrl_bankmachine10_replace))) begin
		ctrl_bankmachine10_produce <= (ctrl_bankmachine10_produce + 1'd1);
	end
	if (ctrl_bankmachine10_do_read) begin
		ctrl_bankmachine10_consume <= (ctrl_bankmachine10_consume + 1'd1);
	end
	if (((ctrl_bankmachine10_syncfifo10_we & ctrl_bankmachine10_syncfifo10_writable) & (~ctrl_bankmachine10_replace))) begin
		if ((~ctrl_bankmachine10_do_read)) begin
			ctrl_bankmachine10_level <= (ctrl_bankmachine10_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine10_do_read) begin
			ctrl_bankmachine10_level <= (ctrl_bankmachine10_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine10_pipe_valid_source_valid) | ctrl_bankmachine10_pipe_valid_source_ready)) begin
		ctrl_bankmachine10_pipe_valid_source_valid <= ctrl_bankmachine10_pipe_valid_sink_valid;
		ctrl_bankmachine10_pipe_valid_source_first <= ctrl_bankmachine10_pipe_valid_sink_first;
		ctrl_bankmachine10_pipe_valid_source_last <= ctrl_bankmachine10_pipe_valid_sink_last;
		ctrl_bankmachine10_pipe_valid_source_payload_we <= ctrl_bankmachine10_pipe_valid_sink_payload_we;
		ctrl_bankmachine10_pipe_valid_source_payload_addr <= ctrl_bankmachine10_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine10_twtpcon_valid) begin
		ctrl_bankmachine10_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine10_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine10_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine10_twtpcon_ready)) begin
			ctrl_bankmachine10_twtpcon_count <= (ctrl_bankmachine10_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine10_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine10_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine10_trccon_valid) begin
		ctrl_bankmachine10_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine10_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine10_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine10_trccon_ready)) begin
			ctrl_bankmachine10_trccon_count <= (ctrl_bankmachine10_trccon_count - 1'd1);
			if ((ctrl_bankmachine10_trccon_count == 1'd1)) begin
				ctrl_bankmachine10_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine10_trascon_valid) begin
		ctrl_bankmachine10_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine10_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine10_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine10_trascon_ready)) begin
			ctrl_bankmachine10_trascon_count <= (ctrl_bankmachine10_trascon_count - 1'd1);
			if ((ctrl_bankmachine10_trascon_count == 1'd1)) begin
				ctrl_bankmachine10_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine10_trtpcon_valid) begin
		ctrl_bankmachine10_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine10_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine10_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine10_trtpcon_ready)) begin
			ctrl_bankmachine10_trtpcon_count <= (ctrl_bankmachine10_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine10_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine10_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine10_state <= bankmachine10_next_state;
	if (ctrl_bankmachine11_row_close) begin
		ctrl_bankmachine11_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine11_row_open) begin
			ctrl_bankmachine11_row_opened <= 1'd1;
			ctrl_bankmachine11_row <= ctrl_bankmachine11_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine11_syncfifo11_we & ctrl_bankmachine11_syncfifo11_writable) & (~ctrl_bankmachine11_replace))) begin
		ctrl_bankmachine11_produce <= (ctrl_bankmachine11_produce + 1'd1);
	end
	if (ctrl_bankmachine11_do_read) begin
		ctrl_bankmachine11_consume <= (ctrl_bankmachine11_consume + 1'd1);
	end
	if (((ctrl_bankmachine11_syncfifo11_we & ctrl_bankmachine11_syncfifo11_writable) & (~ctrl_bankmachine11_replace))) begin
		if ((~ctrl_bankmachine11_do_read)) begin
			ctrl_bankmachine11_level <= (ctrl_bankmachine11_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine11_do_read) begin
			ctrl_bankmachine11_level <= (ctrl_bankmachine11_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine11_pipe_valid_source_valid) | ctrl_bankmachine11_pipe_valid_source_ready)) begin
		ctrl_bankmachine11_pipe_valid_source_valid <= ctrl_bankmachine11_pipe_valid_sink_valid;
		ctrl_bankmachine11_pipe_valid_source_first <= ctrl_bankmachine11_pipe_valid_sink_first;
		ctrl_bankmachine11_pipe_valid_source_last <= ctrl_bankmachine11_pipe_valid_sink_last;
		ctrl_bankmachine11_pipe_valid_source_payload_we <= ctrl_bankmachine11_pipe_valid_sink_payload_we;
		ctrl_bankmachine11_pipe_valid_source_payload_addr <= ctrl_bankmachine11_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine11_twtpcon_valid) begin
		ctrl_bankmachine11_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine11_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine11_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine11_twtpcon_ready)) begin
			ctrl_bankmachine11_twtpcon_count <= (ctrl_bankmachine11_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine11_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine11_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine11_trccon_valid) begin
		ctrl_bankmachine11_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine11_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine11_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine11_trccon_ready)) begin
			ctrl_bankmachine11_trccon_count <= (ctrl_bankmachine11_trccon_count - 1'd1);
			if ((ctrl_bankmachine11_trccon_count == 1'd1)) begin
				ctrl_bankmachine11_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine11_trascon_valid) begin
		ctrl_bankmachine11_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine11_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine11_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine11_trascon_ready)) begin
			ctrl_bankmachine11_trascon_count <= (ctrl_bankmachine11_trascon_count - 1'd1);
			if ((ctrl_bankmachine11_trascon_count == 1'd1)) begin
				ctrl_bankmachine11_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine11_trtpcon_valid) begin
		ctrl_bankmachine11_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine11_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine11_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine11_trtpcon_ready)) begin
			ctrl_bankmachine11_trtpcon_count <= (ctrl_bankmachine11_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine11_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine11_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine11_state <= bankmachine11_next_state;
	if (ctrl_bankmachine12_row_close) begin
		ctrl_bankmachine12_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine12_row_open) begin
			ctrl_bankmachine12_row_opened <= 1'd1;
			ctrl_bankmachine12_row <= ctrl_bankmachine12_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine12_syncfifo12_we & ctrl_bankmachine12_syncfifo12_writable) & (~ctrl_bankmachine12_replace))) begin
		ctrl_bankmachine12_produce <= (ctrl_bankmachine12_produce + 1'd1);
	end
	if (ctrl_bankmachine12_do_read) begin
		ctrl_bankmachine12_consume <= (ctrl_bankmachine12_consume + 1'd1);
	end
	if (((ctrl_bankmachine12_syncfifo12_we & ctrl_bankmachine12_syncfifo12_writable) & (~ctrl_bankmachine12_replace))) begin
		if ((~ctrl_bankmachine12_do_read)) begin
			ctrl_bankmachine12_level <= (ctrl_bankmachine12_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine12_do_read) begin
			ctrl_bankmachine12_level <= (ctrl_bankmachine12_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine12_pipe_valid_source_valid) | ctrl_bankmachine12_pipe_valid_source_ready)) begin
		ctrl_bankmachine12_pipe_valid_source_valid <= ctrl_bankmachine12_pipe_valid_sink_valid;
		ctrl_bankmachine12_pipe_valid_source_first <= ctrl_bankmachine12_pipe_valid_sink_first;
		ctrl_bankmachine12_pipe_valid_source_last <= ctrl_bankmachine12_pipe_valid_sink_last;
		ctrl_bankmachine12_pipe_valid_source_payload_we <= ctrl_bankmachine12_pipe_valid_sink_payload_we;
		ctrl_bankmachine12_pipe_valid_source_payload_addr <= ctrl_bankmachine12_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine12_twtpcon_valid) begin
		ctrl_bankmachine12_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine12_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine12_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine12_twtpcon_ready)) begin
			ctrl_bankmachine12_twtpcon_count <= (ctrl_bankmachine12_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine12_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine12_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine12_trccon_valid) begin
		ctrl_bankmachine12_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine12_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine12_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine12_trccon_ready)) begin
			ctrl_bankmachine12_trccon_count <= (ctrl_bankmachine12_trccon_count - 1'd1);
			if ((ctrl_bankmachine12_trccon_count == 1'd1)) begin
				ctrl_bankmachine12_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine12_trascon_valid) begin
		ctrl_bankmachine12_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine12_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine12_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine12_trascon_ready)) begin
			ctrl_bankmachine12_trascon_count <= (ctrl_bankmachine12_trascon_count - 1'd1);
			if ((ctrl_bankmachine12_trascon_count == 1'd1)) begin
				ctrl_bankmachine12_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine12_trtpcon_valid) begin
		ctrl_bankmachine12_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine12_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine12_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine12_trtpcon_ready)) begin
			ctrl_bankmachine12_trtpcon_count <= (ctrl_bankmachine12_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine12_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine12_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine12_state <= bankmachine12_next_state;
	if (ctrl_bankmachine13_row_close) begin
		ctrl_bankmachine13_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine13_row_open) begin
			ctrl_bankmachine13_row_opened <= 1'd1;
			ctrl_bankmachine13_row <= ctrl_bankmachine13_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine13_syncfifo13_we & ctrl_bankmachine13_syncfifo13_writable) & (~ctrl_bankmachine13_replace))) begin
		ctrl_bankmachine13_produce <= (ctrl_bankmachine13_produce + 1'd1);
	end
	if (ctrl_bankmachine13_do_read) begin
		ctrl_bankmachine13_consume <= (ctrl_bankmachine13_consume + 1'd1);
	end
	if (((ctrl_bankmachine13_syncfifo13_we & ctrl_bankmachine13_syncfifo13_writable) & (~ctrl_bankmachine13_replace))) begin
		if ((~ctrl_bankmachine13_do_read)) begin
			ctrl_bankmachine13_level <= (ctrl_bankmachine13_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine13_do_read) begin
			ctrl_bankmachine13_level <= (ctrl_bankmachine13_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine13_pipe_valid_source_valid) | ctrl_bankmachine13_pipe_valid_source_ready)) begin
		ctrl_bankmachine13_pipe_valid_source_valid <= ctrl_bankmachine13_pipe_valid_sink_valid;
		ctrl_bankmachine13_pipe_valid_source_first <= ctrl_bankmachine13_pipe_valid_sink_first;
		ctrl_bankmachine13_pipe_valid_source_last <= ctrl_bankmachine13_pipe_valid_sink_last;
		ctrl_bankmachine13_pipe_valid_source_payload_we <= ctrl_bankmachine13_pipe_valid_sink_payload_we;
		ctrl_bankmachine13_pipe_valid_source_payload_addr <= ctrl_bankmachine13_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine13_twtpcon_valid) begin
		ctrl_bankmachine13_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine13_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine13_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine13_twtpcon_ready)) begin
			ctrl_bankmachine13_twtpcon_count <= (ctrl_bankmachine13_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine13_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine13_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine13_trccon_valid) begin
		ctrl_bankmachine13_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine13_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine13_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine13_trccon_ready)) begin
			ctrl_bankmachine13_trccon_count <= (ctrl_bankmachine13_trccon_count - 1'd1);
			if ((ctrl_bankmachine13_trccon_count == 1'd1)) begin
				ctrl_bankmachine13_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine13_trascon_valid) begin
		ctrl_bankmachine13_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine13_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine13_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine13_trascon_ready)) begin
			ctrl_bankmachine13_trascon_count <= (ctrl_bankmachine13_trascon_count - 1'd1);
			if ((ctrl_bankmachine13_trascon_count == 1'd1)) begin
				ctrl_bankmachine13_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine13_trtpcon_valid) begin
		ctrl_bankmachine13_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine13_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine13_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine13_trtpcon_ready)) begin
			ctrl_bankmachine13_trtpcon_count <= (ctrl_bankmachine13_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine13_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine13_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine13_state <= bankmachine13_next_state;
	if (ctrl_bankmachine14_row_close) begin
		ctrl_bankmachine14_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine14_row_open) begin
			ctrl_bankmachine14_row_opened <= 1'd1;
			ctrl_bankmachine14_row <= ctrl_bankmachine14_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine14_syncfifo14_we & ctrl_bankmachine14_syncfifo14_writable) & (~ctrl_bankmachine14_replace))) begin
		ctrl_bankmachine14_produce <= (ctrl_bankmachine14_produce + 1'd1);
	end
	if (ctrl_bankmachine14_do_read) begin
		ctrl_bankmachine14_consume <= (ctrl_bankmachine14_consume + 1'd1);
	end
	if (((ctrl_bankmachine14_syncfifo14_we & ctrl_bankmachine14_syncfifo14_writable) & (~ctrl_bankmachine14_replace))) begin
		if ((~ctrl_bankmachine14_do_read)) begin
			ctrl_bankmachine14_level <= (ctrl_bankmachine14_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine14_do_read) begin
			ctrl_bankmachine14_level <= (ctrl_bankmachine14_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine14_pipe_valid_source_valid) | ctrl_bankmachine14_pipe_valid_source_ready)) begin
		ctrl_bankmachine14_pipe_valid_source_valid <= ctrl_bankmachine14_pipe_valid_sink_valid;
		ctrl_bankmachine14_pipe_valid_source_first <= ctrl_bankmachine14_pipe_valid_sink_first;
		ctrl_bankmachine14_pipe_valid_source_last <= ctrl_bankmachine14_pipe_valid_sink_last;
		ctrl_bankmachine14_pipe_valid_source_payload_we <= ctrl_bankmachine14_pipe_valid_sink_payload_we;
		ctrl_bankmachine14_pipe_valid_source_payload_addr <= ctrl_bankmachine14_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine14_twtpcon_valid) begin
		ctrl_bankmachine14_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine14_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine14_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine14_twtpcon_ready)) begin
			ctrl_bankmachine14_twtpcon_count <= (ctrl_bankmachine14_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine14_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine14_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine14_trccon_valid) begin
		ctrl_bankmachine14_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine14_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine14_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine14_trccon_ready)) begin
			ctrl_bankmachine14_trccon_count <= (ctrl_bankmachine14_trccon_count - 1'd1);
			if ((ctrl_bankmachine14_trccon_count == 1'd1)) begin
				ctrl_bankmachine14_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine14_trascon_valid) begin
		ctrl_bankmachine14_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine14_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine14_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine14_trascon_ready)) begin
			ctrl_bankmachine14_trascon_count <= (ctrl_bankmachine14_trascon_count - 1'd1);
			if ((ctrl_bankmachine14_trascon_count == 1'd1)) begin
				ctrl_bankmachine14_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine14_trtpcon_valid) begin
		ctrl_bankmachine14_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine14_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine14_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine14_trtpcon_ready)) begin
			ctrl_bankmachine14_trtpcon_count <= (ctrl_bankmachine14_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine14_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine14_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine14_state <= bankmachine14_next_state;
	if (ctrl_bankmachine15_row_close) begin
		ctrl_bankmachine15_row_opened <= 1'd0;
	end else begin
		if (ctrl_bankmachine15_row_open) begin
			ctrl_bankmachine15_row_opened <= 1'd1;
			ctrl_bankmachine15_row <= ctrl_bankmachine15_source_source_payload_addr[21:7];
		end
	end
	if (((ctrl_bankmachine15_syncfifo15_we & ctrl_bankmachine15_syncfifo15_writable) & (~ctrl_bankmachine15_replace))) begin
		ctrl_bankmachine15_produce <= (ctrl_bankmachine15_produce + 1'd1);
	end
	if (ctrl_bankmachine15_do_read) begin
		ctrl_bankmachine15_consume <= (ctrl_bankmachine15_consume + 1'd1);
	end
	if (((ctrl_bankmachine15_syncfifo15_we & ctrl_bankmachine15_syncfifo15_writable) & (~ctrl_bankmachine15_replace))) begin
		if ((~ctrl_bankmachine15_do_read)) begin
			ctrl_bankmachine15_level <= (ctrl_bankmachine15_level + 1'd1);
		end
	end else begin
		if (ctrl_bankmachine15_do_read) begin
			ctrl_bankmachine15_level <= (ctrl_bankmachine15_level - 1'd1);
		end
	end
	if (((~ctrl_bankmachine15_pipe_valid_source_valid) | ctrl_bankmachine15_pipe_valid_source_ready)) begin
		ctrl_bankmachine15_pipe_valid_source_valid <= ctrl_bankmachine15_pipe_valid_sink_valid;
		ctrl_bankmachine15_pipe_valid_source_first <= ctrl_bankmachine15_pipe_valid_sink_first;
		ctrl_bankmachine15_pipe_valid_source_last <= ctrl_bankmachine15_pipe_valid_sink_last;
		ctrl_bankmachine15_pipe_valid_source_payload_we <= ctrl_bankmachine15_pipe_valid_sink_payload_we;
		ctrl_bankmachine15_pipe_valid_source_payload_addr <= ctrl_bankmachine15_pipe_valid_sink_payload_addr;
	end
	if (ctrl_bankmachine15_twtpcon_valid) begin
		ctrl_bankmachine15_twtpcon_count <= 4'd8;
		if (1'd0) begin
			ctrl_bankmachine15_twtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine15_twtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine15_twtpcon_ready)) begin
			ctrl_bankmachine15_twtpcon_count <= (ctrl_bankmachine15_twtpcon_count - 1'd1);
			if ((ctrl_bankmachine15_twtpcon_count == 1'd1)) begin
				ctrl_bankmachine15_twtpcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine15_trccon_valid) begin
		ctrl_bankmachine15_trccon_count <= 4'd9;
		if (1'd0) begin
			ctrl_bankmachine15_trccon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine15_trccon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine15_trccon_ready)) begin
			ctrl_bankmachine15_trccon_count <= (ctrl_bankmachine15_trccon_count - 1'd1);
			if ((ctrl_bankmachine15_trccon_count == 1'd1)) begin
				ctrl_bankmachine15_trccon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine15_trascon_valid) begin
		ctrl_bankmachine15_trascon_count <= 3'd7;
		if (1'd0) begin
			ctrl_bankmachine15_trascon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine15_trascon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine15_trascon_ready)) begin
			ctrl_bankmachine15_trascon_count <= (ctrl_bankmachine15_trascon_count - 1'd1);
			if ((ctrl_bankmachine15_trascon_count == 1'd1)) begin
				ctrl_bankmachine15_trascon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_bankmachine15_trtpcon_valid) begin
		ctrl_bankmachine15_trtpcon_count <= 2'd2;
		if (1'd0) begin
			ctrl_bankmachine15_trtpcon_ready <= 1'd1;
		end else begin
			ctrl_bankmachine15_trtpcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_bankmachine15_trtpcon_ready)) begin
			ctrl_bankmachine15_trtpcon_count <= (ctrl_bankmachine15_trtpcon_count - 1'd1);
			if ((ctrl_bankmachine15_trtpcon_count == 1'd1)) begin
				ctrl_bankmachine15_trtpcon_ready <= 1'd1;
			end
		end
	end
	bankmachine15_state <= bankmachine15_next_state;
	if ((~ctrl_en0)) begin
		ctrl_time0 <= 6'd63;
	end else begin
		if ((~ctrl_max_time0)) begin
			ctrl_time0 <= (ctrl_time0 - 1'd1);
		end
	end
	if ((~ctrl_en1)) begin
		ctrl_time1 <= 5'd31;
	end else begin
		if ((~ctrl_max_time1)) begin
			ctrl_time1 <= (ctrl_time1 - 1'd1);
		end
	end
	if (ctrl_choose_cmd_ce) begin
		case (ctrl_choose_cmd_grant)
			1'd0: begin
				if (ctrl_choose_cmd_request[1]) begin
					ctrl_choose_cmd_grant <= 1'd1;
				end else begin
					if (ctrl_choose_cmd_request[2]) begin
						ctrl_choose_cmd_grant <= 2'd2;
					end else begin
						if (ctrl_choose_cmd_request[3]) begin
							ctrl_choose_cmd_grant <= 2'd3;
						end else begin
							if (ctrl_choose_cmd_request[4]) begin
								ctrl_choose_cmd_grant <= 3'd4;
							end else begin
								if (ctrl_choose_cmd_request[5]) begin
									ctrl_choose_cmd_grant <= 3'd5;
								end else begin
									if (ctrl_choose_cmd_request[6]) begin
										ctrl_choose_cmd_grant <= 3'd6;
									end else begin
										if (ctrl_choose_cmd_request[7]) begin
											ctrl_choose_cmd_grant <= 3'd7;
										end else begin
											if (ctrl_choose_cmd_request[8]) begin
												ctrl_choose_cmd_grant <= 4'd8;
											end else begin
												if (ctrl_choose_cmd_request[9]) begin
													ctrl_choose_cmd_grant <= 4'd9;
												end else begin
													if (ctrl_choose_cmd_request[10]) begin
														ctrl_choose_cmd_grant <= 4'd10;
													end else begin
														if (ctrl_choose_cmd_request[11]) begin
															ctrl_choose_cmd_grant <= 4'd11;
														end else begin
															if (ctrl_choose_cmd_request[12]) begin
																ctrl_choose_cmd_grant <= 4'd12;
															end else begin
																if (ctrl_choose_cmd_request[13]) begin
																	ctrl_choose_cmd_grant <= 4'd13;
																end else begin
																	if (ctrl_choose_cmd_request[14]) begin
																		ctrl_choose_cmd_grant <= 4'd14;
																	end else begin
																		if (ctrl_choose_cmd_request[15]) begin
																			ctrl_choose_cmd_grant <= 4'd15;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			1'd1: begin
				if (ctrl_choose_cmd_request[2]) begin
					ctrl_choose_cmd_grant <= 2'd2;
				end else begin
					if (ctrl_choose_cmd_request[3]) begin
						ctrl_choose_cmd_grant <= 2'd3;
					end else begin
						if (ctrl_choose_cmd_request[4]) begin
							ctrl_choose_cmd_grant <= 3'd4;
						end else begin
							if (ctrl_choose_cmd_request[5]) begin
								ctrl_choose_cmd_grant <= 3'd5;
							end else begin
								if (ctrl_choose_cmd_request[6]) begin
									ctrl_choose_cmd_grant <= 3'd6;
								end else begin
									if (ctrl_choose_cmd_request[7]) begin
										ctrl_choose_cmd_grant <= 3'd7;
									end else begin
										if (ctrl_choose_cmd_request[8]) begin
											ctrl_choose_cmd_grant <= 4'd8;
										end else begin
											if (ctrl_choose_cmd_request[9]) begin
												ctrl_choose_cmd_grant <= 4'd9;
											end else begin
												if (ctrl_choose_cmd_request[10]) begin
													ctrl_choose_cmd_grant <= 4'd10;
												end else begin
													if (ctrl_choose_cmd_request[11]) begin
														ctrl_choose_cmd_grant <= 4'd11;
													end else begin
														if (ctrl_choose_cmd_request[12]) begin
															ctrl_choose_cmd_grant <= 4'd12;
														end else begin
															if (ctrl_choose_cmd_request[13]) begin
																ctrl_choose_cmd_grant <= 4'd13;
															end else begin
																if (ctrl_choose_cmd_request[14]) begin
																	ctrl_choose_cmd_grant <= 4'd14;
																end else begin
																	if (ctrl_choose_cmd_request[15]) begin
																		ctrl_choose_cmd_grant <= 4'd15;
																	end else begin
																		if (ctrl_choose_cmd_request[0]) begin
																			ctrl_choose_cmd_grant <= 1'd0;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			2'd2: begin
				if (ctrl_choose_cmd_request[3]) begin
					ctrl_choose_cmd_grant <= 2'd3;
				end else begin
					if (ctrl_choose_cmd_request[4]) begin
						ctrl_choose_cmd_grant <= 3'd4;
					end else begin
						if (ctrl_choose_cmd_request[5]) begin
							ctrl_choose_cmd_grant <= 3'd5;
						end else begin
							if (ctrl_choose_cmd_request[6]) begin
								ctrl_choose_cmd_grant <= 3'd6;
							end else begin
								if (ctrl_choose_cmd_request[7]) begin
									ctrl_choose_cmd_grant <= 3'd7;
								end else begin
									if (ctrl_choose_cmd_request[8]) begin
										ctrl_choose_cmd_grant <= 4'd8;
									end else begin
										if (ctrl_choose_cmd_request[9]) begin
											ctrl_choose_cmd_grant <= 4'd9;
										end else begin
											if (ctrl_choose_cmd_request[10]) begin
												ctrl_choose_cmd_grant <= 4'd10;
											end else begin
												if (ctrl_choose_cmd_request[11]) begin
													ctrl_choose_cmd_grant <= 4'd11;
												end else begin
													if (ctrl_choose_cmd_request[12]) begin
														ctrl_choose_cmd_grant <= 4'd12;
													end else begin
														if (ctrl_choose_cmd_request[13]) begin
															ctrl_choose_cmd_grant <= 4'd13;
														end else begin
															if (ctrl_choose_cmd_request[14]) begin
																ctrl_choose_cmd_grant <= 4'd14;
															end else begin
																if (ctrl_choose_cmd_request[15]) begin
																	ctrl_choose_cmd_grant <= 4'd15;
																end else begin
																	if (ctrl_choose_cmd_request[0]) begin
																		ctrl_choose_cmd_grant <= 1'd0;
																	end else begin
																		if (ctrl_choose_cmd_request[1]) begin
																			ctrl_choose_cmd_grant <= 1'd1;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			2'd3: begin
				if (ctrl_choose_cmd_request[4]) begin
					ctrl_choose_cmd_grant <= 3'd4;
				end else begin
					if (ctrl_choose_cmd_request[5]) begin
						ctrl_choose_cmd_grant <= 3'd5;
					end else begin
						if (ctrl_choose_cmd_request[6]) begin
							ctrl_choose_cmd_grant <= 3'd6;
						end else begin
							if (ctrl_choose_cmd_request[7]) begin
								ctrl_choose_cmd_grant <= 3'd7;
							end else begin
								if (ctrl_choose_cmd_request[8]) begin
									ctrl_choose_cmd_grant <= 4'd8;
								end else begin
									if (ctrl_choose_cmd_request[9]) begin
										ctrl_choose_cmd_grant <= 4'd9;
									end else begin
										if (ctrl_choose_cmd_request[10]) begin
											ctrl_choose_cmd_grant <= 4'd10;
										end else begin
											if (ctrl_choose_cmd_request[11]) begin
												ctrl_choose_cmd_grant <= 4'd11;
											end else begin
												if (ctrl_choose_cmd_request[12]) begin
													ctrl_choose_cmd_grant <= 4'd12;
												end else begin
													if (ctrl_choose_cmd_request[13]) begin
														ctrl_choose_cmd_grant <= 4'd13;
													end else begin
														if (ctrl_choose_cmd_request[14]) begin
															ctrl_choose_cmd_grant <= 4'd14;
														end else begin
															if (ctrl_choose_cmd_request[15]) begin
																ctrl_choose_cmd_grant <= 4'd15;
															end else begin
																if (ctrl_choose_cmd_request[0]) begin
																	ctrl_choose_cmd_grant <= 1'd0;
																end else begin
																	if (ctrl_choose_cmd_request[1]) begin
																		ctrl_choose_cmd_grant <= 1'd1;
																	end else begin
																		if (ctrl_choose_cmd_request[2]) begin
																			ctrl_choose_cmd_grant <= 2'd2;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd4: begin
				if (ctrl_choose_cmd_request[5]) begin
					ctrl_choose_cmd_grant <= 3'd5;
				end else begin
					if (ctrl_choose_cmd_request[6]) begin
						ctrl_choose_cmd_grant <= 3'd6;
					end else begin
						if (ctrl_choose_cmd_request[7]) begin
							ctrl_choose_cmd_grant <= 3'd7;
						end else begin
							if (ctrl_choose_cmd_request[8]) begin
								ctrl_choose_cmd_grant <= 4'd8;
							end else begin
								if (ctrl_choose_cmd_request[9]) begin
									ctrl_choose_cmd_grant <= 4'd9;
								end else begin
									if (ctrl_choose_cmd_request[10]) begin
										ctrl_choose_cmd_grant <= 4'd10;
									end else begin
										if (ctrl_choose_cmd_request[11]) begin
											ctrl_choose_cmd_grant <= 4'd11;
										end else begin
											if (ctrl_choose_cmd_request[12]) begin
												ctrl_choose_cmd_grant <= 4'd12;
											end else begin
												if (ctrl_choose_cmd_request[13]) begin
													ctrl_choose_cmd_grant <= 4'd13;
												end else begin
													if (ctrl_choose_cmd_request[14]) begin
														ctrl_choose_cmd_grant <= 4'd14;
													end else begin
														if (ctrl_choose_cmd_request[15]) begin
															ctrl_choose_cmd_grant <= 4'd15;
														end else begin
															if (ctrl_choose_cmd_request[0]) begin
																ctrl_choose_cmd_grant <= 1'd0;
															end else begin
																if (ctrl_choose_cmd_request[1]) begin
																	ctrl_choose_cmd_grant <= 1'd1;
																end else begin
																	if (ctrl_choose_cmd_request[2]) begin
																		ctrl_choose_cmd_grant <= 2'd2;
																	end else begin
																		if (ctrl_choose_cmd_request[3]) begin
																			ctrl_choose_cmd_grant <= 2'd3;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd5: begin
				if (ctrl_choose_cmd_request[6]) begin
					ctrl_choose_cmd_grant <= 3'd6;
				end else begin
					if (ctrl_choose_cmd_request[7]) begin
						ctrl_choose_cmd_grant <= 3'd7;
					end else begin
						if (ctrl_choose_cmd_request[8]) begin
							ctrl_choose_cmd_grant <= 4'd8;
						end else begin
							if (ctrl_choose_cmd_request[9]) begin
								ctrl_choose_cmd_grant <= 4'd9;
							end else begin
								if (ctrl_choose_cmd_request[10]) begin
									ctrl_choose_cmd_grant <= 4'd10;
								end else begin
									if (ctrl_choose_cmd_request[11]) begin
										ctrl_choose_cmd_grant <= 4'd11;
									end else begin
										if (ctrl_choose_cmd_request[12]) begin
											ctrl_choose_cmd_grant <= 4'd12;
										end else begin
											if (ctrl_choose_cmd_request[13]) begin
												ctrl_choose_cmd_grant <= 4'd13;
											end else begin
												if (ctrl_choose_cmd_request[14]) begin
													ctrl_choose_cmd_grant <= 4'd14;
												end else begin
													if (ctrl_choose_cmd_request[15]) begin
														ctrl_choose_cmd_grant <= 4'd15;
													end else begin
														if (ctrl_choose_cmd_request[0]) begin
															ctrl_choose_cmd_grant <= 1'd0;
														end else begin
															if (ctrl_choose_cmd_request[1]) begin
																ctrl_choose_cmd_grant <= 1'd1;
															end else begin
																if (ctrl_choose_cmd_request[2]) begin
																	ctrl_choose_cmd_grant <= 2'd2;
																end else begin
																	if (ctrl_choose_cmd_request[3]) begin
																		ctrl_choose_cmd_grant <= 2'd3;
																	end else begin
																		if (ctrl_choose_cmd_request[4]) begin
																			ctrl_choose_cmd_grant <= 3'd4;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd6: begin
				if (ctrl_choose_cmd_request[7]) begin
					ctrl_choose_cmd_grant <= 3'd7;
				end else begin
					if (ctrl_choose_cmd_request[8]) begin
						ctrl_choose_cmd_grant <= 4'd8;
					end else begin
						if (ctrl_choose_cmd_request[9]) begin
							ctrl_choose_cmd_grant <= 4'd9;
						end else begin
							if (ctrl_choose_cmd_request[10]) begin
								ctrl_choose_cmd_grant <= 4'd10;
							end else begin
								if (ctrl_choose_cmd_request[11]) begin
									ctrl_choose_cmd_grant <= 4'd11;
								end else begin
									if (ctrl_choose_cmd_request[12]) begin
										ctrl_choose_cmd_grant <= 4'd12;
									end else begin
										if (ctrl_choose_cmd_request[13]) begin
											ctrl_choose_cmd_grant <= 4'd13;
										end else begin
											if (ctrl_choose_cmd_request[14]) begin
												ctrl_choose_cmd_grant <= 4'd14;
											end else begin
												if (ctrl_choose_cmd_request[15]) begin
													ctrl_choose_cmd_grant <= 4'd15;
												end else begin
													if (ctrl_choose_cmd_request[0]) begin
														ctrl_choose_cmd_grant <= 1'd0;
													end else begin
														if (ctrl_choose_cmd_request[1]) begin
															ctrl_choose_cmd_grant <= 1'd1;
														end else begin
															if (ctrl_choose_cmd_request[2]) begin
																ctrl_choose_cmd_grant <= 2'd2;
															end else begin
																if (ctrl_choose_cmd_request[3]) begin
																	ctrl_choose_cmd_grant <= 2'd3;
																end else begin
																	if (ctrl_choose_cmd_request[4]) begin
																		ctrl_choose_cmd_grant <= 3'd4;
																	end else begin
																		if (ctrl_choose_cmd_request[5]) begin
																			ctrl_choose_cmd_grant <= 3'd5;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd7: begin
				if (ctrl_choose_cmd_request[8]) begin
					ctrl_choose_cmd_grant <= 4'd8;
				end else begin
					if (ctrl_choose_cmd_request[9]) begin
						ctrl_choose_cmd_grant <= 4'd9;
					end else begin
						if (ctrl_choose_cmd_request[10]) begin
							ctrl_choose_cmd_grant <= 4'd10;
						end else begin
							if (ctrl_choose_cmd_request[11]) begin
								ctrl_choose_cmd_grant <= 4'd11;
							end else begin
								if (ctrl_choose_cmd_request[12]) begin
									ctrl_choose_cmd_grant <= 4'd12;
								end else begin
									if (ctrl_choose_cmd_request[13]) begin
										ctrl_choose_cmd_grant <= 4'd13;
									end else begin
										if (ctrl_choose_cmd_request[14]) begin
											ctrl_choose_cmd_grant <= 4'd14;
										end else begin
											if (ctrl_choose_cmd_request[15]) begin
												ctrl_choose_cmd_grant <= 4'd15;
											end else begin
												if (ctrl_choose_cmd_request[0]) begin
													ctrl_choose_cmd_grant <= 1'd0;
												end else begin
													if (ctrl_choose_cmd_request[1]) begin
														ctrl_choose_cmd_grant <= 1'd1;
													end else begin
														if (ctrl_choose_cmd_request[2]) begin
															ctrl_choose_cmd_grant <= 2'd2;
														end else begin
															if (ctrl_choose_cmd_request[3]) begin
																ctrl_choose_cmd_grant <= 2'd3;
															end else begin
																if (ctrl_choose_cmd_request[4]) begin
																	ctrl_choose_cmd_grant <= 3'd4;
																end else begin
																	if (ctrl_choose_cmd_request[5]) begin
																		ctrl_choose_cmd_grant <= 3'd5;
																	end else begin
																		if (ctrl_choose_cmd_request[6]) begin
																			ctrl_choose_cmd_grant <= 3'd6;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd8: begin
				if (ctrl_choose_cmd_request[9]) begin
					ctrl_choose_cmd_grant <= 4'd9;
				end else begin
					if (ctrl_choose_cmd_request[10]) begin
						ctrl_choose_cmd_grant <= 4'd10;
					end else begin
						if (ctrl_choose_cmd_request[11]) begin
							ctrl_choose_cmd_grant <= 4'd11;
						end else begin
							if (ctrl_choose_cmd_request[12]) begin
								ctrl_choose_cmd_grant <= 4'd12;
							end else begin
								if (ctrl_choose_cmd_request[13]) begin
									ctrl_choose_cmd_grant <= 4'd13;
								end else begin
									if (ctrl_choose_cmd_request[14]) begin
										ctrl_choose_cmd_grant <= 4'd14;
									end else begin
										if (ctrl_choose_cmd_request[15]) begin
											ctrl_choose_cmd_grant <= 4'd15;
										end else begin
											if (ctrl_choose_cmd_request[0]) begin
												ctrl_choose_cmd_grant <= 1'd0;
											end else begin
												if (ctrl_choose_cmd_request[1]) begin
													ctrl_choose_cmd_grant <= 1'd1;
												end else begin
													if (ctrl_choose_cmd_request[2]) begin
														ctrl_choose_cmd_grant <= 2'd2;
													end else begin
														if (ctrl_choose_cmd_request[3]) begin
															ctrl_choose_cmd_grant <= 2'd3;
														end else begin
															if (ctrl_choose_cmd_request[4]) begin
																ctrl_choose_cmd_grant <= 3'd4;
															end else begin
																if (ctrl_choose_cmd_request[5]) begin
																	ctrl_choose_cmd_grant <= 3'd5;
																end else begin
																	if (ctrl_choose_cmd_request[6]) begin
																		ctrl_choose_cmd_grant <= 3'd6;
																	end else begin
																		if (ctrl_choose_cmd_request[7]) begin
																			ctrl_choose_cmd_grant <= 3'd7;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd9: begin
				if (ctrl_choose_cmd_request[10]) begin
					ctrl_choose_cmd_grant <= 4'd10;
				end else begin
					if (ctrl_choose_cmd_request[11]) begin
						ctrl_choose_cmd_grant <= 4'd11;
					end else begin
						if (ctrl_choose_cmd_request[12]) begin
							ctrl_choose_cmd_grant <= 4'd12;
						end else begin
							if (ctrl_choose_cmd_request[13]) begin
								ctrl_choose_cmd_grant <= 4'd13;
							end else begin
								if (ctrl_choose_cmd_request[14]) begin
									ctrl_choose_cmd_grant <= 4'd14;
								end else begin
									if (ctrl_choose_cmd_request[15]) begin
										ctrl_choose_cmd_grant <= 4'd15;
									end else begin
										if (ctrl_choose_cmd_request[0]) begin
											ctrl_choose_cmd_grant <= 1'd0;
										end else begin
											if (ctrl_choose_cmd_request[1]) begin
												ctrl_choose_cmd_grant <= 1'd1;
											end else begin
												if (ctrl_choose_cmd_request[2]) begin
													ctrl_choose_cmd_grant <= 2'd2;
												end else begin
													if (ctrl_choose_cmd_request[3]) begin
														ctrl_choose_cmd_grant <= 2'd3;
													end else begin
														if (ctrl_choose_cmd_request[4]) begin
															ctrl_choose_cmd_grant <= 3'd4;
														end else begin
															if (ctrl_choose_cmd_request[5]) begin
																ctrl_choose_cmd_grant <= 3'd5;
															end else begin
																if (ctrl_choose_cmd_request[6]) begin
																	ctrl_choose_cmd_grant <= 3'd6;
																end else begin
																	if (ctrl_choose_cmd_request[7]) begin
																		ctrl_choose_cmd_grant <= 3'd7;
																	end else begin
																		if (ctrl_choose_cmd_request[8]) begin
																			ctrl_choose_cmd_grant <= 4'd8;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd10: begin
				if (ctrl_choose_cmd_request[11]) begin
					ctrl_choose_cmd_grant <= 4'd11;
				end else begin
					if (ctrl_choose_cmd_request[12]) begin
						ctrl_choose_cmd_grant <= 4'd12;
					end else begin
						if (ctrl_choose_cmd_request[13]) begin
							ctrl_choose_cmd_grant <= 4'd13;
						end else begin
							if (ctrl_choose_cmd_request[14]) begin
								ctrl_choose_cmd_grant <= 4'd14;
							end else begin
								if (ctrl_choose_cmd_request[15]) begin
									ctrl_choose_cmd_grant <= 4'd15;
								end else begin
									if (ctrl_choose_cmd_request[0]) begin
										ctrl_choose_cmd_grant <= 1'd0;
									end else begin
										if (ctrl_choose_cmd_request[1]) begin
											ctrl_choose_cmd_grant <= 1'd1;
										end else begin
											if (ctrl_choose_cmd_request[2]) begin
												ctrl_choose_cmd_grant <= 2'd2;
											end else begin
												if (ctrl_choose_cmd_request[3]) begin
													ctrl_choose_cmd_grant <= 2'd3;
												end else begin
													if (ctrl_choose_cmd_request[4]) begin
														ctrl_choose_cmd_grant <= 3'd4;
													end else begin
														if (ctrl_choose_cmd_request[5]) begin
															ctrl_choose_cmd_grant <= 3'd5;
														end else begin
															if (ctrl_choose_cmd_request[6]) begin
																ctrl_choose_cmd_grant <= 3'd6;
															end else begin
																if (ctrl_choose_cmd_request[7]) begin
																	ctrl_choose_cmd_grant <= 3'd7;
																end else begin
																	if (ctrl_choose_cmd_request[8]) begin
																		ctrl_choose_cmd_grant <= 4'd8;
																	end else begin
																		if (ctrl_choose_cmd_request[9]) begin
																			ctrl_choose_cmd_grant <= 4'd9;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd11: begin
				if (ctrl_choose_cmd_request[12]) begin
					ctrl_choose_cmd_grant <= 4'd12;
				end else begin
					if (ctrl_choose_cmd_request[13]) begin
						ctrl_choose_cmd_grant <= 4'd13;
					end else begin
						if (ctrl_choose_cmd_request[14]) begin
							ctrl_choose_cmd_grant <= 4'd14;
						end else begin
							if (ctrl_choose_cmd_request[15]) begin
								ctrl_choose_cmd_grant <= 4'd15;
							end else begin
								if (ctrl_choose_cmd_request[0]) begin
									ctrl_choose_cmd_grant <= 1'd0;
								end else begin
									if (ctrl_choose_cmd_request[1]) begin
										ctrl_choose_cmd_grant <= 1'd1;
									end else begin
										if (ctrl_choose_cmd_request[2]) begin
											ctrl_choose_cmd_grant <= 2'd2;
										end else begin
											if (ctrl_choose_cmd_request[3]) begin
												ctrl_choose_cmd_grant <= 2'd3;
											end else begin
												if (ctrl_choose_cmd_request[4]) begin
													ctrl_choose_cmd_grant <= 3'd4;
												end else begin
													if (ctrl_choose_cmd_request[5]) begin
														ctrl_choose_cmd_grant <= 3'd5;
													end else begin
														if (ctrl_choose_cmd_request[6]) begin
															ctrl_choose_cmd_grant <= 3'd6;
														end else begin
															if (ctrl_choose_cmd_request[7]) begin
																ctrl_choose_cmd_grant <= 3'd7;
															end else begin
																if (ctrl_choose_cmd_request[8]) begin
																	ctrl_choose_cmd_grant <= 4'd8;
																end else begin
																	if (ctrl_choose_cmd_request[9]) begin
																		ctrl_choose_cmd_grant <= 4'd9;
																	end else begin
																		if (ctrl_choose_cmd_request[10]) begin
																			ctrl_choose_cmd_grant <= 4'd10;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd12: begin
				if (ctrl_choose_cmd_request[13]) begin
					ctrl_choose_cmd_grant <= 4'd13;
				end else begin
					if (ctrl_choose_cmd_request[14]) begin
						ctrl_choose_cmd_grant <= 4'd14;
					end else begin
						if (ctrl_choose_cmd_request[15]) begin
							ctrl_choose_cmd_grant <= 4'd15;
						end else begin
							if (ctrl_choose_cmd_request[0]) begin
								ctrl_choose_cmd_grant <= 1'd0;
							end else begin
								if (ctrl_choose_cmd_request[1]) begin
									ctrl_choose_cmd_grant <= 1'd1;
								end else begin
									if (ctrl_choose_cmd_request[2]) begin
										ctrl_choose_cmd_grant <= 2'd2;
									end else begin
										if (ctrl_choose_cmd_request[3]) begin
											ctrl_choose_cmd_grant <= 2'd3;
										end else begin
											if (ctrl_choose_cmd_request[4]) begin
												ctrl_choose_cmd_grant <= 3'd4;
											end else begin
												if (ctrl_choose_cmd_request[5]) begin
													ctrl_choose_cmd_grant <= 3'd5;
												end else begin
													if (ctrl_choose_cmd_request[6]) begin
														ctrl_choose_cmd_grant <= 3'd6;
													end else begin
														if (ctrl_choose_cmd_request[7]) begin
															ctrl_choose_cmd_grant <= 3'd7;
														end else begin
															if (ctrl_choose_cmd_request[8]) begin
																ctrl_choose_cmd_grant <= 4'd8;
															end else begin
																if (ctrl_choose_cmd_request[9]) begin
																	ctrl_choose_cmd_grant <= 4'd9;
																end else begin
																	if (ctrl_choose_cmd_request[10]) begin
																		ctrl_choose_cmd_grant <= 4'd10;
																	end else begin
																		if (ctrl_choose_cmd_request[11]) begin
																			ctrl_choose_cmd_grant <= 4'd11;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd13: begin
				if (ctrl_choose_cmd_request[14]) begin
					ctrl_choose_cmd_grant <= 4'd14;
				end else begin
					if (ctrl_choose_cmd_request[15]) begin
						ctrl_choose_cmd_grant <= 4'd15;
					end else begin
						if (ctrl_choose_cmd_request[0]) begin
							ctrl_choose_cmd_grant <= 1'd0;
						end else begin
							if (ctrl_choose_cmd_request[1]) begin
								ctrl_choose_cmd_grant <= 1'd1;
							end else begin
								if (ctrl_choose_cmd_request[2]) begin
									ctrl_choose_cmd_grant <= 2'd2;
								end else begin
									if (ctrl_choose_cmd_request[3]) begin
										ctrl_choose_cmd_grant <= 2'd3;
									end else begin
										if (ctrl_choose_cmd_request[4]) begin
											ctrl_choose_cmd_grant <= 3'd4;
										end else begin
											if (ctrl_choose_cmd_request[5]) begin
												ctrl_choose_cmd_grant <= 3'd5;
											end else begin
												if (ctrl_choose_cmd_request[6]) begin
													ctrl_choose_cmd_grant <= 3'd6;
												end else begin
													if (ctrl_choose_cmd_request[7]) begin
														ctrl_choose_cmd_grant <= 3'd7;
													end else begin
														if (ctrl_choose_cmd_request[8]) begin
															ctrl_choose_cmd_grant <= 4'd8;
														end else begin
															if (ctrl_choose_cmd_request[9]) begin
																ctrl_choose_cmd_grant <= 4'd9;
															end else begin
																if (ctrl_choose_cmd_request[10]) begin
																	ctrl_choose_cmd_grant <= 4'd10;
																end else begin
																	if (ctrl_choose_cmd_request[11]) begin
																		ctrl_choose_cmd_grant <= 4'd11;
																	end else begin
																		if (ctrl_choose_cmd_request[12]) begin
																			ctrl_choose_cmd_grant <= 4'd12;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd14: begin
				if (ctrl_choose_cmd_request[15]) begin
					ctrl_choose_cmd_grant <= 4'd15;
				end else begin
					if (ctrl_choose_cmd_request[0]) begin
						ctrl_choose_cmd_grant <= 1'd0;
					end else begin
						if (ctrl_choose_cmd_request[1]) begin
							ctrl_choose_cmd_grant <= 1'd1;
						end else begin
							if (ctrl_choose_cmd_request[2]) begin
								ctrl_choose_cmd_grant <= 2'd2;
							end else begin
								if (ctrl_choose_cmd_request[3]) begin
									ctrl_choose_cmd_grant <= 2'd3;
								end else begin
									if (ctrl_choose_cmd_request[4]) begin
										ctrl_choose_cmd_grant <= 3'd4;
									end else begin
										if (ctrl_choose_cmd_request[5]) begin
											ctrl_choose_cmd_grant <= 3'd5;
										end else begin
											if (ctrl_choose_cmd_request[6]) begin
												ctrl_choose_cmd_grant <= 3'd6;
											end else begin
												if (ctrl_choose_cmd_request[7]) begin
													ctrl_choose_cmd_grant <= 3'd7;
												end else begin
													if (ctrl_choose_cmd_request[8]) begin
														ctrl_choose_cmd_grant <= 4'd8;
													end else begin
														if (ctrl_choose_cmd_request[9]) begin
															ctrl_choose_cmd_grant <= 4'd9;
														end else begin
															if (ctrl_choose_cmd_request[10]) begin
																ctrl_choose_cmd_grant <= 4'd10;
															end else begin
																if (ctrl_choose_cmd_request[11]) begin
																	ctrl_choose_cmd_grant <= 4'd11;
																end else begin
																	if (ctrl_choose_cmd_request[12]) begin
																		ctrl_choose_cmd_grant <= 4'd12;
																	end else begin
																		if (ctrl_choose_cmd_request[13]) begin
																			ctrl_choose_cmd_grant <= 4'd13;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd15: begin
				if (ctrl_choose_cmd_request[0]) begin
					ctrl_choose_cmd_grant <= 1'd0;
				end else begin
					if (ctrl_choose_cmd_request[1]) begin
						ctrl_choose_cmd_grant <= 1'd1;
					end else begin
						if (ctrl_choose_cmd_request[2]) begin
							ctrl_choose_cmd_grant <= 2'd2;
						end else begin
							if (ctrl_choose_cmd_request[3]) begin
								ctrl_choose_cmd_grant <= 2'd3;
							end else begin
								if (ctrl_choose_cmd_request[4]) begin
									ctrl_choose_cmd_grant <= 3'd4;
								end else begin
									if (ctrl_choose_cmd_request[5]) begin
										ctrl_choose_cmd_grant <= 3'd5;
									end else begin
										if (ctrl_choose_cmd_request[6]) begin
											ctrl_choose_cmd_grant <= 3'd6;
										end else begin
											if (ctrl_choose_cmd_request[7]) begin
												ctrl_choose_cmd_grant <= 3'd7;
											end else begin
												if (ctrl_choose_cmd_request[8]) begin
													ctrl_choose_cmd_grant <= 4'd8;
												end else begin
													if (ctrl_choose_cmd_request[9]) begin
														ctrl_choose_cmd_grant <= 4'd9;
													end else begin
														if (ctrl_choose_cmd_request[10]) begin
															ctrl_choose_cmd_grant <= 4'd10;
														end else begin
															if (ctrl_choose_cmd_request[11]) begin
																ctrl_choose_cmd_grant <= 4'd11;
															end else begin
																if (ctrl_choose_cmd_request[12]) begin
																	ctrl_choose_cmd_grant <= 4'd12;
																end else begin
																	if (ctrl_choose_cmd_request[13]) begin
																		ctrl_choose_cmd_grant <= 4'd13;
																	end else begin
																		if (ctrl_choose_cmd_request[14]) begin
																			ctrl_choose_cmd_grant <= 4'd14;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
		endcase
	end
	if (ctrl_choose_req_ce) begin
		case (ctrl_choose_req_grant)
			1'd0: begin
				if (ctrl_choose_req_request[1]) begin
					ctrl_choose_req_grant <= 1'd1;
				end else begin
					if (ctrl_choose_req_request[2]) begin
						ctrl_choose_req_grant <= 2'd2;
					end else begin
						if (ctrl_choose_req_request[3]) begin
							ctrl_choose_req_grant <= 2'd3;
						end else begin
							if (ctrl_choose_req_request[4]) begin
								ctrl_choose_req_grant <= 3'd4;
							end else begin
								if (ctrl_choose_req_request[5]) begin
									ctrl_choose_req_grant <= 3'd5;
								end else begin
									if (ctrl_choose_req_request[6]) begin
										ctrl_choose_req_grant <= 3'd6;
									end else begin
										if (ctrl_choose_req_request[7]) begin
											ctrl_choose_req_grant <= 3'd7;
										end else begin
											if (ctrl_choose_req_request[8]) begin
												ctrl_choose_req_grant <= 4'd8;
											end else begin
												if (ctrl_choose_req_request[9]) begin
													ctrl_choose_req_grant <= 4'd9;
												end else begin
													if (ctrl_choose_req_request[10]) begin
														ctrl_choose_req_grant <= 4'd10;
													end else begin
														if (ctrl_choose_req_request[11]) begin
															ctrl_choose_req_grant <= 4'd11;
														end else begin
															if (ctrl_choose_req_request[12]) begin
																ctrl_choose_req_grant <= 4'd12;
															end else begin
																if (ctrl_choose_req_request[13]) begin
																	ctrl_choose_req_grant <= 4'd13;
																end else begin
																	if (ctrl_choose_req_request[14]) begin
																		ctrl_choose_req_grant <= 4'd14;
																	end else begin
																		if (ctrl_choose_req_request[15]) begin
																			ctrl_choose_req_grant <= 4'd15;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			1'd1: begin
				if (ctrl_choose_req_request[2]) begin
					ctrl_choose_req_grant <= 2'd2;
				end else begin
					if (ctrl_choose_req_request[3]) begin
						ctrl_choose_req_grant <= 2'd3;
					end else begin
						if (ctrl_choose_req_request[4]) begin
							ctrl_choose_req_grant <= 3'd4;
						end else begin
							if (ctrl_choose_req_request[5]) begin
								ctrl_choose_req_grant <= 3'd5;
							end else begin
								if (ctrl_choose_req_request[6]) begin
									ctrl_choose_req_grant <= 3'd6;
								end else begin
									if (ctrl_choose_req_request[7]) begin
										ctrl_choose_req_grant <= 3'd7;
									end else begin
										if (ctrl_choose_req_request[8]) begin
											ctrl_choose_req_grant <= 4'd8;
										end else begin
											if (ctrl_choose_req_request[9]) begin
												ctrl_choose_req_grant <= 4'd9;
											end else begin
												if (ctrl_choose_req_request[10]) begin
													ctrl_choose_req_grant <= 4'd10;
												end else begin
													if (ctrl_choose_req_request[11]) begin
														ctrl_choose_req_grant <= 4'd11;
													end else begin
														if (ctrl_choose_req_request[12]) begin
															ctrl_choose_req_grant <= 4'd12;
														end else begin
															if (ctrl_choose_req_request[13]) begin
																ctrl_choose_req_grant <= 4'd13;
															end else begin
																if (ctrl_choose_req_request[14]) begin
																	ctrl_choose_req_grant <= 4'd14;
																end else begin
																	if (ctrl_choose_req_request[15]) begin
																		ctrl_choose_req_grant <= 4'd15;
																	end else begin
																		if (ctrl_choose_req_request[0]) begin
																			ctrl_choose_req_grant <= 1'd0;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			2'd2: begin
				if (ctrl_choose_req_request[3]) begin
					ctrl_choose_req_grant <= 2'd3;
				end else begin
					if (ctrl_choose_req_request[4]) begin
						ctrl_choose_req_grant <= 3'd4;
					end else begin
						if (ctrl_choose_req_request[5]) begin
							ctrl_choose_req_grant <= 3'd5;
						end else begin
							if (ctrl_choose_req_request[6]) begin
								ctrl_choose_req_grant <= 3'd6;
							end else begin
								if (ctrl_choose_req_request[7]) begin
									ctrl_choose_req_grant <= 3'd7;
								end else begin
									if (ctrl_choose_req_request[8]) begin
										ctrl_choose_req_grant <= 4'd8;
									end else begin
										if (ctrl_choose_req_request[9]) begin
											ctrl_choose_req_grant <= 4'd9;
										end else begin
											if (ctrl_choose_req_request[10]) begin
												ctrl_choose_req_grant <= 4'd10;
											end else begin
												if (ctrl_choose_req_request[11]) begin
													ctrl_choose_req_grant <= 4'd11;
												end else begin
													if (ctrl_choose_req_request[12]) begin
														ctrl_choose_req_grant <= 4'd12;
													end else begin
														if (ctrl_choose_req_request[13]) begin
															ctrl_choose_req_grant <= 4'd13;
														end else begin
															if (ctrl_choose_req_request[14]) begin
																ctrl_choose_req_grant <= 4'd14;
															end else begin
																if (ctrl_choose_req_request[15]) begin
																	ctrl_choose_req_grant <= 4'd15;
																end else begin
																	if (ctrl_choose_req_request[0]) begin
																		ctrl_choose_req_grant <= 1'd0;
																	end else begin
																		if (ctrl_choose_req_request[1]) begin
																			ctrl_choose_req_grant <= 1'd1;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			2'd3: begin
				if (ctrl_choose_req_request[4]) begin
					ctrl_choose_req_grant <= 3'd4;
				end else begin
					if (ctrl_choose_req_request[5]) begin
						ctrl_choose_req_grant <= 3'd5;
					end else begin
						if (ctrl_choose_req_request[6]) begin
							ctrl_choose_req_grant <= 3'd6;
						end else begin
							if (ctrl_choose_req_request[7]) begin
								ctrl_choose_req_grant <= 3'd7;
							end else begin
								if (ctrl_choose_req_request[8]) begin
									ctrl_choose_req_grant <= 4'd8;
								end else begin
									if (ctrl_choose_req_request[9]) begin
										ctrl_choose_req_grant <= 4'd9;
									end else begin
										if (ctrl_choose_req_request[10]) begin
											ctrl_choose_req_grant <= 4'd10;
										end else begin
											if (ctrl_choose_req_request[11]) begin
												ctrl_choose_req_grant <= 4'd11;
											end else begin
												if (ctrl_choose_req_request[12]) begin
													ctrl_choose_req_grant <= 4'd12;
												end else begin
													if (ctrl_choose_req_request[13]) begin
														ctrl_choose_req_grant <= 4'd13;
													end else begin
														if (ctrl_choose_req_request[14]) begin
															ctrl_choose_req_grant <= 4'd14;
														end else begin
															if (ctrl_choose_req_request[15]) begin
																ctrl_choose_req_grant <= 4'd15;
															end else begin
																if (ctrl_choose_req_request[0]) begin
																	ctrl_choose_req_grant <= 1'd0;
																end else begin
																	if (ctrl_choose_req_request[1]) begin
																		ctrl_choose_req_grant <= 1'd1;
																	end else begin
																		if (ctrl_choose_req_request[2]) begin
																			ctrl_choose_req_grant <= 2'd2;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd4: begin
				if (ctrl_choose_req_request[5]) begin
					ctrl_choose_req_grant <= 3'd5;
				end else begin
					if (ctrl_choose_req_request[6]) begin
						ctrl_choose_req_grant <= 3'd6;
					end else begin
						if (ctrl_choose_req_request[7]) begin
							ctrl_choose_req_grant <= 3'd7;
						end else begin
							if (ctrl_choose_req_request[8]) begin
								ctrl_choose_req_grant <= 4'd8;
							end else begin
								if (ctrl_choose_req_request[9]) begin
									ctrl_choose_req_grant <= 4'd9;
								end else begin
									if (ctrl_choose_req_request[10]) begin
										ctrl_choose_req_grant <= 4'd10;
									end else begin
										if (ctrl_choose_req_request[11]) begin
											ctrl_choose_req_grant <= 4'd11;
										end else begin
											if (ctrl_choose_req_request[12]) begin
												ctrl_choose_req_grant <= 4'd12;
											end else begin
												if (ctrl_choose_req_request[13]) begin
													ctrl_choose_req_grant <= 4'd13;
												end else begin
													if (ctrl_choose_req_request[14]) begin
														ctrl_choose_req_grant <= 4'd14;
													end else begin
														if (ctrl_choose_req_request[15]) begin
															ctrl_choose_req_grant <= 4'd15;
														end else begin
															if (ctrl_choose_req_request[0]) begin
																ctrl_choose_req_grant <= 1'd0;
															end else begin
																if (ctrl_choose_req_request[1]) begin
																	ctrl_choose_req_grant <= 1'd1;
																end else begin
																	if (ctrl_choose_req_request[2]) begin
																		ctrl_choose_req_grant <= 2'd2;
																	end else begin
																		if (ctrl_choose_req_request[3]) begin
																			ctrl_choose_req_grant <= 2'd3;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd5: begin
				if (ctrl_choose_req_request[6]) begin
					ctrl_choose_req_grant <= 3'd6;
				end else begin
					if (ctrl_choose_req_request[7]) begin
						ctrl_choose_req_grant <= 3'd7;
					end else begin
						if (ctrl_choose_req_request[8]) begin
							ctrl_choose_req_grant <= 4'd8;
						end else begin
							if (ctrl_choose_req_request[9]) begin
								ctrl_choose_req_grant <= 4'd9;
							end else begin
								if (ctrl_choose_req_request[10]) begin
									ctrl_choose_req_grant <= 4'd10;
								end else begin
									if (ctrl_choose_req_request[11]) begin
										ctrl_choose_req_grant <= 4'd11;
									end else begin
										if (ctrl_choose_req_request[12]) begin
											ctrl_choose_req_grant <= 4'd12;
										end else begin
											if (ctrl_choose_req_request[13]) begin
												ctrl_choose_req_grant <= 4'd13;
											end else begin
												if (ctrl_choose_req_request[14]) begin
													ctrl_choose_req_grant <= 4'd14;
												end else begin
													if (ctrl_choose_req_request[15]) begin
														ctrl_choose_req_grant <= 4'd15;
													end else begin
														if (ctrl_choose_req_request[0]) begin
															ctrl_choose_req_grant <= 1'd0;
														end else begin
															if (ctrl_choose_req_request[1]) begin
																ctrl_choose_req_grant <= 1'd1;
															end else begin
																if (ctrl_choose_req_request[2]) begin
																	ctrl_choose_req_grant <= 2'd2;
																end else begin
																	if (ctrl_choose_req_request[3]) begin
																		ctrl_choose_req_grant <= 2'd3;
																	end else begin
																		if (ctrl_choose_req_request[4]) begin
																			ctrl_choose_req_grant <= 3'd4;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd6: begin
				if (ctrl_choose_req_request[7]) begin
					ctrl_choose_req_grant <= 3'd7;
				end else begin
					if (ctrl_choose_req_request[8]) begin
						ctrl_choose_req_grant <= 4'd8;
					end else begin
						if (ctrl_choose_req_request[9]) begin
							ctrl_choose_req_grant <= 4'd9;
						end else begin
							if (ctrl_choose_req_request[10]) begin
								ctrl_choose_req_grant <= 4'd10;
							end else begin
								if (ctrl_choose_req_request[11]) begin
									ctrl_choose_req_grant <= 4'd11;
								end else begin
									if (ctrl_choose_req_request[12]) begin
										ctrl_choose_req_grant <= 4'd12;
									end else begin
										if (ctrl_choose_req_request[13]) begin
											ctrl_choose_req_grant <= 4'd13;
										end else begin
											if (ctrl_choose_req_request[14]) begin
												ctrl_choose_req_grant <= 4'd14;
											end else begin
												if (ctrl_choose_req_request[15]) begin
													ctrl_choose_req_grant <= 4'd15;
												end else begin
													if (ctrl_choose_req_request[0]) begin
														ctrl_choose_req_grant <= 1'd0;
													end else begin
														if (ctrl_choose_req_request[1]) begin
															ctrl_choose_req_grant <= 1'd1;
														end else begin
															if (ctrl_choose_req_request[2]) begin
																ctrl_choose_req_grant <= 2'd2;
															end else begin
																if (ctrl_choose_req_request[3]) begin
																	ctrl_choose_req_grant <= 2'd3;
																end else begin
																	if (ctrl_choose_req_request[4]) begin
																		ctrl_choose_req_grant <= 3'd4;
																	end else begin
																		if (ctrl_choose_req_request[5]) begin
																			ctrl_choose_req_grant <= 3'd5;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			3'd7: begin
				if (ctrl_choose_req_request[8]) begin
					ctrl_choose_req_grant <= 4'd8;
				end else begin
					if (ctrl_choose_req_request[9]) begin
						ctrl_choose_req_grant <= 4'd9;
					end else begin
						if (ctrl_choose_req_request[10]) begin
							ctrl_choose_req_grant <= 4'd10;
						end else begin
							if (ctrl_choose_req_request[11]) begin
								ctrl_choose_req_grant <= 4'd11;
							end else begin
								if (ctrl_choose_req_request[12]) begin
									ctrl_choose_req_grant <= 4'd12;
								end else begin
									if (ctrl_choose_req_request[13]) begin
										ctrl_choose_req_grant <= 4'd13;
									end else begin
										if (ctrl_choose_req_request[14]) begin
											ctrl_choose_req_grant <= 4'd14;
										end else begin
											if (ctrl_choose_req_request[15]) begin
												ctrl_choose_req_grant <= 4'd15;
											end else begin
												if (ctrl_choose_req_request[0]) begin
													ctrl_choose_req_grant <= 1'd0;
												end else begin
													if (ctrl_choose_req_request[1]) begin
														ctrl_choose_req_grant <= 1'd1;
													end else begin
														if (ctrl_choose_req_request[2]) begin
															ctrl_choose_req_grant <= 2'd2;
														end else begin
															if (ctrl_choose_req_request[3]) begin
																ctrl_choose_req_grant <= 2'd3;
															end else begin
																if (ctrl_choose_req_request[4]) begin
																	ctrl_choose_req_grant <= 3'd4;
																end else begin
																	if (ctrl_choose_req_request[5]) begin
																		ctrl_choose_req_grant <= 3'd5;
																	end else begin
																		if (ctrl_choose_req_request[6]) begin
																			ctrl_choose_req_grant <= 3'd6;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd8: begin
				if (ctrl_choose_req_request[9]) begin
					ctrl_choose_req_grant <= 4'd9;
				end else begin
					if (ctrl_choose_req_request[10]) begin
						ctrl_choose_req_grant <= 4'd10;
					end else begin
						if (ctrl_choose_req_request[11]) begin
							ctrl_choose_req_grant <= 4'd11;
						end else begin
							if (ctrl_choose_req_request[12]) begin
								ctrl_choose_req_grant <= 4'd12;
							end else begin
								if (ctrl_choose_req_request[13]) begin
									ctrl_choose_req_grant <= 4'd13;
								end else begin
									if (ctrl_choose_req_request[14]) begin
										ctrl_choose_req_grant <= 4'd14;
									end else begin
										if (ctrl_choose_req_request[15]) begin
											ctrl_choose_req_grant <= 4'd15;
										end else begin
											if (ctrl_choose_req_request[0]) begin
												ctrl_choose_req_grant <= 1'd0;
											end else begin
												if (ctrl_choose_req_request[1]) begin
													ctrl_choose_req_grant <= 1'd1;
												end else begin
													if (ctrl_choose_req_request[2]) begin
														ctrl_choose_req_grant <= 2'd2;
													end else begin
														if (ctrl_choose_req_request[3]) begin
															ctrl_choose_req_grant <= 2'd3;
														end else begin
															if (ctrl_choose_req_request[4]) begin
																ctrl_choose_req_grant <= 3'd4;
															end else begin
																if (ctrl_choose_req_request[5]) begin
																	ctrl_choose_req_grant <= 3'd5;
																end else begin
																	if (ctrl_choose_req_request[6]) begin
																		ctrl_choose_req_grant <= 3'd6;
																	end else begin
																		if (ctrl_choose_req_request[7]) begin
																			ctrl_choose_req_grant <= 3'd7;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd9: begin
				if (ctrl_choose_req_request[10]) begin
					ctrl_choose_req_grant <= 4'd10;
				end else begin
					if (ctrl_choose_req_request[11]) begin
						ctrl_choose_req_grant <= 4'd11;
					end else begin
						if (ctrl_choose_req_request[12]) begin
							ctrl_choose_req_grant <= 4'd12;
						end else begin
							if (ctrl_choose_req_request[13]) begin
								ctrl_choose_req_grant <= 4'd13;
							end else begin
								if (ctrl_choose_req_request[14]) begin
									ctrl_choose_req_grant <= 4'd14;
								end else begin
									if (ctrl_choose_req_request[15]) begin
										ctrl_choose_req_grant <= 4'd15;
									end else begin
										if (ctrl_choose_req_request[0]) begin
											ctrl_choose_req_grant <= 1'd0;
										end else begin
											if (ctrl_choose_req_request[1]) begin
												ctrl_choose_req_grant <= 1'd1;
											end else begin
												if (ctrl_choose_req_request[2]) begin
													ctrl_choose_req_grant <= 2'd2;
												end else begin
													if (ctrl_choose_req_request[3]) begin
														ctrl_choose_req_grant <= 2'd3;
													end else begin
														if (ctrl_choose_req_request[4]) begin
															ctrl_choose_req_grant <= 3'd4;
														end else begin
															if (ctrl_choose_req_request[5]) begin
																ctrl_choose_req_grant <= 3'd5;
															end else begin
																if (ctrl_choose_req_request[6]) begin
																	ctrl_choose_req_grant <= 3'd6;
																end else begin
																	if (ctrl_choose_req_request[7]) begin
																		ctrl_choose_req_grant <= 3'd7;
																	end else begin
																		if (ctrl_choose_req_request[8]) begin
																			ctrl_choose_req_grant <= 4'd8;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd10: begin
				if (ctrl_choose_req_request[11]) begin
					ctrl_choose_req_grant <= 4'd11;
				end else begin
					if (ctrl_choose_req_request[12]) begin
						ctrl_choose_req_grant <= 4'd12;
					end else begin
						if (ctrl_choose_req_request[13]) begin
							ctrl_choose_req_grant <= 4'd13;
						end else begin
							if (ctrl_choose_req_request[14]) begin
								ctrl_choose_req_grant <= 4'd14;
							end else begin
								if (ctrl_choose_req_request[15]) begin
									ctrl_choose_req_grant <= 4'd15;
								end else begin
									if (ctrl_choose_req_request[0]) begin
										ctrl_choose_req_grant <= 1'd0;
									end else begin
										if (ctrl_choose_req_request[1]) begin
											ctrl_choose_req_grant <= 1'd1;
										end else begin
											if (ctrl_choose_req_request[2]) begin
												ctrl_choose_req_grant <= 2'd2;
											end else begin
												if (ctrl_choose_req_request[3]) begin
													ctrl_choose_req_grant <= 2'd3;
												end else begin
													if (ctrl_choose_req_request[4]) begin
														ctrl_choose_req_grant <= 3'd4;
													end else begin
														if (ctrl_choose_req_request[5]) begin
															ctrl_choose_req_grant <= 3'd5;
														end else begin
															if (ctrl_choose_req_request[6]) begin
																ctrl_choose_req_grant <= 3'd6;
															end else begin
																if (ctrl_choose_req_request[7]) begin
																	ctrl_choose_req_grant <= 3'd7;
																end else begin
																	if (ctrl_choose_req_request[8]) begin
																		ctrl_choose_req_grant <= 4'd8;
																	end else begin
																		if (ctrl_choose_req_request[9]) begin
																			ctrl_choose_req_grant <= 4'd9;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd11: begin
				if (ctrl_choose_req_request[12]) begin
					ctrl_choose_req_grant <= 4'd12;
				end else begin
					if (ctrl_choose_req_request[13]) begin
						ctrl_choose_req_grant <= 4'd13;
					end else begin
						if (ctrl_choose_req_request[14]) begin
							ctrl_choose_req_grant <= 4'd14;
						end else begin
							if (ctrl_choose_req_request[15]) begin
								ctrl_choose_req_grant <= 4'd15;
							end else begin
								if (ctrl_choose_req_request[0]) begin
									ctrl_choose_req_grant <= 1'd0;
								end else begin
									if (ctrl_choose_req_request[1]) begin
										ctrl_choose_req_grant <= 1'd1;
									end else begin
										if (ctrl_choose_req_request[2]) begin
											ctrl_choose_req_grant <= 2'd2;
										end else begin
											if (ctrl_choose_req_request[3]) begin
												ctrl_choose_req_grant <= 2'd3;
											end else begin
												if (ctrl_choose_req_request[4]) begin
													ctrl_choose_req_grant <= 3'd4;
												end else begin
													if (ctrl_choose_req_request[5]) begin
														ctrl_choose_req_grant <= 3'd5;
													end else begin
														if (ctrl_choose_req_request[6]) begin
															ctrl_choose_req_grant <= 3'd6;
														end else begin
															if (ctrl_choose_req_request[7]) begin
																ctrl_choose_req_grant <= 3'd7;
															end else begin
																if (ctrl_choose_req_request[8]) begin
																	ctrl_choose_req_grant <= 4'd8;
																end else begin
																	if (ctrl_choose_req_request[9]) begin
																		ctrl_choose_req_grant <= 4'd9;
																	end else begin
																		if (ctrl_choose_req_request[10]) begin
																			ctrl_choose_req_grant <= 4'd10;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd12: begin
				if (ctrl_choose_req_request[13]) begin
					ctrl_choose_req_grant <= 4'd13;
				end else begin
					if (ctrl_choose_req_request[14]) begin
						ctrl_choose_req_grant <= 4'd14;
					end else begin
						if (ctrl_choose_req_request[15]) begin
							ctrl_choose_req_grant <= 4'd15;
						end else begin
							if (ctrl_choose_req_request[0]) begin
								ctrl_choose_req_grant <= 1'd0;
							end else begin
								if (ctrl_choose_req_request[1]) begin
									ctrl_choose_req_grant <= 1'd1;
								end else begin
									if (ctrl_choose_req_request[2]) begin
										ctrl_choose_req_grant <= 2'd2;
									end else begin
										if (ctrl_choose_req_request[3]) begin
											ctrl_choose_req_grant <= 2'd3;
										end else begin
											if (ctrl_choose_req_request[4]) begin
												ctrl_choose_req_grant <= 3'd4;
											end else begin
												if (ctrl_choose_req_request[5]) begin
													ctrl_choose_req_grant <= 3'd5;
												end else begin
													if (ctrl_choose_req_request[6]) begin
														ctrl_choose_req_grant <= 3'd6;
													end else begin
														if (ctrl_choose_req_request[7]) begin
															ctrl_choose_req_grant <= 3'd7;
														end else begin
															if (ctrl_choose_req_request[8]) begin
																ctrl_choose_req_grant <= 4'd8;
															end else begin
																if (ctrl_choose_req_request[9]) begin
																	ctrl_choose_req_grant <= 4'd9;
																end else begin
																	if (ctrl_choose_req_request[10]) begin
																		ctrl_choose_req_grant <= 4'd10;
																	end else begin
																		if (ctrl_choose_req_request[11]) begin
																			ctrl_choose_req_grant <= 4'd11;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd13: begin
				if (ctrl_choose_req_request[14]) begin
					ctrl_choose_req_grant <= 4'd14;
				end else begin
					if (ctrl_choose_req_request[15]) begin
						ctrl_choose_req_grant <= 4'd15;
					end else begin
						if (ctrl_choose_req_request[0]) begin
							ctrl_choose_req_grant <= 1'd0;
						end else begin
							if (ctrl_choose_req_request[1]) begin
								ctrl_choose_req_grant <= 1'd1;
							end else begin
								if (ctrl_choose_req_request[2]) begin
									ctrl_choose_req_grant <= 2'd2;
								end else begin
									if (ctrl_choose_req_request[3]) begin
										ctrl_choose_req_grant <= 2'd3;
									end else begin
										if (ctrl_choose_req_request[4]) begin
											ctrl_choose_req_grant <= 3'd4;
										end else begin
											if (ctrl_choose_req_request[5]) begin
												ctrl_choose_req_grant <= 3'd5;
											end else begin
												if (ctrl_choose_req_request[6]) begin
													ctrl_choose_req_grant <= 3'd6;
												end else begin
													if (ctrl_choose_req_request[7]) begin
														ctrl_choose_req_grant <= 3'd7;
													end else begin
														if (ctrl_choose_req_request[8]) begin
															ctrl_choose_req_grant <= 4'd8;
														end else begin
															if (ctrl_choose_req_request[9]) begin
																ctrl_choose_req_grant <= 4'd9;
															end else begin
																if (ctrl_choose_req_request[10]) begin
																	ctrl_choose_req_grant <= 4'd10;
																end else begin
																	if (ctrl_choose_req_request[11]) begin
																		ctrl_choose_req_grant <= 4'd11;
																	end else begin
																		if (ctrl_choose_req_request[12]) begin
																			ctrl_choose_req_grant <= 4'd12;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd14: begin
				if (ctrl_choose_req_request[15]) begin
					ctrl_choose_req_grant <= 4'd15;
				end else begin
					if (ctrl_choose_req_request[0]) begin
						ctrl_choose_req_grant <= 1'd0;
					end else begin
						if (ctrl_choose_req_request[1]) begin
							ctrl_choose_req_grant <= 1'd1;
						end else begin
							if (ctrl_choose_req_request[2]) begin
								ctrl_choose_req_grant <= 2'd2;
							end else begin
								if (ctrl_choose_req_request[3]) begin
									ctrl_choose_req_grant <= 2'd3;
								end else begin
									if (ctrl_choose_req_request[4]) begin
										ctrl_choose_req_grant <= 3'd4;
									end else begin
										if (ctrl_choose_req_request[5]) begin
											ctrl_choose_req_grant <= 3'd5;
										end else begin
											if (ctrl_choose_req_request[6]) begin
												ctrl_choose_req_grant <= 3'd6;
											end else begin
												if (ctrl_choose_req_request[7]) begin
													ctrl_choose_req_grant <= 3'd7;
												end else begin
													if (ctrl_choose_req_request[8]) begin
														ctrl_choose_req_grant <= 4'd8;
													end else begin
														if (ctrl_choose_req_request[9]) begin
															ctrl_choose_req_grant <= 4'd9;
														end else begin
															if (ctrl_choose_req_request[10]) begin
																ctrl_choose_req_grant <= 4'd10;
															end else begin
																if (ctrl_choose_req_request[11]) begin
																	ctrl_choose_req_grant <= 4'd11;
																end else begin
																	if (ctrl_choose_req_request[12]) begin
																		ctrl_choose_req_grant <= 4'd12;
																	end else begin
																		if (ctrl_choose_req_request[13]) begin
																			ctrl_choose_req_grant <= 4'd13;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
			4'd15: begin
				if (ctrl_choose_req_request[0]) begin
					ctrl_choose_req_grant <= 1'd0;
				end else begin
					if (ctrl_choose_req_request[1]) begin
						ctrl_choose_req_grant <= 1'd1;
					end else begin
						if (ctrl_choose_req_request[2]) begin
							ctrl_choose_req_grant <= 2'd2;
						end else begin
							if (ctrl_choose_req_request[3]) begin
								ctrl_choose_req_grant <= 2'd3;
							end else begin
								if (ctrl_choose_req_request[4]) begin
									ctrl_choose_req_grant <= 3'd4;
								end else begin
									if (ctrl_choose_req_request[5]) begin
										ctrl_choose_req_grant <= 3'd5;
									end else begin
										if (ctrl_choose_req_request[6]) begin
											ctrl_choose_req_grant <= 3'd6;
										end else begin
											if (ctrl_choose_req_request[7]) begin
												ctrl_choose_req_grant <= 3'd7;
											end else begin
												if (ctrl_choose_req_request[8]) begin
													ctrl_choose_req_grant <= 4'd8;
												end else begin
													if (ctrl_choose_req_request[9]) begin
														ctrl_choose_req_grant <= 4'd9;
													end else begin
														if (ctrl_choose_req_request[10]) begin
															ctrl_choose_req_grant <= 4'd10;
														end else begin
															if (ctrl_choose_req_request[11]) begin
																ctrl_choose_req_grant <= 4'd11;
															end else begin
																if (ctrl_choose_req_request[12]) begin
																	ctrl_choose_req_grant <= 4'd12;
																end else begin
																	if (ctrl_choose_req_request[13]) begin
																		ctrl_choose_req_grant <= 4'd13;
																	end else begin
																		if (ctrl_choose_req_request[14]) begin
																			ctrl_choose_req_grant <= 4'd14;
																		end
																	end
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
		endcase
	end
	ctrl_dfi_p0_cs_n <= 1'd0;
	ctrl_steerer_bank0 <= self0;
	ctrl_steerer_address0 <= self1;
	ctrl_dfi_p0_cas_n <= (~self2);
	ctrl_dfi_p0_ras_n <= (~self3);
	ctrl_dfi_p0_we_n <= (~self4);
	ctrl_dfi_p0_rddata_en <= self5;
	ctrl_dfi_p0_wrdata_en <= self6;
	ctrl_dfi_p1_cs_n <= 1'd0;
	ctrl_steerer_bank1 <= self7;
	ctrl_steerer_address1 <= self8;
	ctrl_dfi_p1_cas_n <= (~self9);
	ctrl_dfi_p1_ras_n <= (~self10);
	ctrl_dfi_p1_we_n <= (~self11);
	ctrl_dfi_p1_rddata_en <= self12;
	ctrl_dfi_p1_wrdata_en <= self13;
	ctrl_dfi_p2_cs_n <= 1'd0;
	ctrl_steerer_bank2 <= self14;
	ctrl_steerer_address2 <= self15;
	ctrl_dfi_p2_cas_n <= (~self16);
	ctrl_dfi_p2_ras_n <= (~self17);
	ctrl_dfi_p2_we_n <= (~self18);
	ctrl_dfi_p2_rddata_en <= self19;
	ctrl_dfi_p2_wrdata_en <= self20;
	ctrl_dfi_p3_cs_n <= 1'd0;
	ctrl_steerer_bank3 <= self21;
	ctrl_steerer_address3 <= self22;
	ctrl_dfi_p3_cas_n <= (~self23);
	ctrl_dfi_p3_ras_n <= (~self24);
	ctrl_dfi_p3_we_n <= (~self25);
	ctrl_dfi_p3_rddata_en <= self26;
	ctrl_dfi_p3_wrdata_en <= self27;
	if (ctrl_trrdcon_valid) begin
		ctrl_trrdcon_count <= 1'd1;
		if (1'd0) begin
			ctrl_trrdcon_ready <= 1'd1;
		end else begin
			ctrl_trrdcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_trrdcon_ready)) begin
			ctrl_trrdcon_count <= (ctrl_trrdcon_count - 1'd1);
			if ((ctrl_trrdcon_count == 1'd1)) begin
				ctrl_trrdcon_ready <= 1'd1;
			end
		end
	end
	ctrl_tfawcon_self <= {ctrl_tfawcon_self, ctrl_tfawcon_valid};
	ctrl_tfawcon_ready <= (ctrl_tfawcon_count < 3'd4);
	if (ctrl_tccdcon_valid) begin
		ctrl_tccdcon_count <= 1'd1;
		if (1'd0) begin
			ctrl_tccdcon_ready <= 1'd1;
		end else begin
			ctrl_tccdcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_tccdcon_ready)) begin
			ctrl_tccdcon_count <= (ctrl_tccdcon_count - 1'd1);
			if ((ctrl_tccdcon_count == 1'd1)) begin
				ctrl_tccdcon_ready <= 1'd1;
			end
		end
	end
	if (ctrl_twtrcon_valid) begin
		ctrl_twtrcon_count <= 3'd7;
		if (1'd0) begin
			ctrl_twtrcon_ready <= 1'd1;
		end else begin
			ctrl_twtrcon_ready <= 1'd0;
		end
	end else begin
		if ((~ctrl_twtrcon_ready)) begin
			ctrl_twtrcon_count <= (ctrl_twtrcon_count - 1'd1);
			if ((ctrl_twtrcon_count == 1'd1)) begin
				ctrl_twtrcon_ready <= 1'd1;
			end
		end
	end
	multiplexer_state <= multiplexer_next_state;
	new_master_wdata_ready0 <= ((((((((((((((((1'd0 | ((roundrobin0_grant == 1'd0) & ctrl_interface_bank0_wdata_ready)) | ((roundrobin1_grant == 1'd0) & ctrl_interface_bank1_wdata_ready)) | ((roundrobin2_grant == 1'd0) & ctrl_interface_bank2_wdata_ready)) | ((roundrobin3_grant == 1'd0) & ctrl_interface_bank3_wdata_ready)) | ((roundrobin4_grant == 1'd0) & ctrl_interface_bank4_wdata_ready)) | ((roundrobin5_grant == 1'd0) & ctrl_interface_bank5_wdata_ready)) | ((roundrobin6_grant == 1'd0) & ctrl_interface_bank6_wdata_ready)) | ((roundrobin7_grant == 1'd0) & ctrl_interface_bank7_wdata_ready)) | ((roundrobin8_grant == 1'd0) & ctrl_interface_bank8_wdata_ready)) | ((roundrobin9_grant == 1'd0) & ctrl_interface_bank9_wdata_ready)) | ((roundrobin10_grant == 1'd0) & ctrl_interface_bank10_wdata_ready)) | ((roundrobin11_grant == 1'd0) & ctrl_interface_bank11_wdata_ready)) | ((roundrobin12_grant == 1'd0) & ctrl_interface_bank12_wdata_ready)) | ((roundrobin13_grant == 1'd0) & ctrl_interface_bank13_wdata_ready)) | ((roundrobin14_grant == 1'd0) & ctrl_interface_bank14_wdata_ready)) | ((roundrobin15_grant == 1'd0) & ctrl_interface_bank15_wdata_ready));
	new_master_wdata_ready1 <= new_master_wdata_ready0;
	new_master_wdata_ready2 <= new_master_wdata_ready1;
	new_master_rdata_valid0 <= ((((((((((((((((1'd0 | ((roundrobin0_grant == 1'd0) & ctrl_interface_bank0_rdata_valid)) | ((roundrobin1_grant == 1'd0) & ctrl_interface_bank1_rdata_valid)) | ((roundrobin2_grant == 1'd0) & ctrl_interface_bank2_rdata_valid)) | ((roundrobin3_grant == 1'd0) & ctrl_interface_bank3_rdata_valid)) | ((roundrobin4_grant == 1'd0) & ctrl_interface_bank4_rdata_valid)) | ((roundrobin5_grant == 1'd0) & ctrl_interface_bank5_rdata_valid)) | ((roundrobin6_grant == 1'd0) & ctrl_interface_bank6_rdata_valid)) | ((roundrobin7_grant == 1'd0) & ctrl_interface_bank7_rdata_valid)) | ((roundrobin8_grant == 1'd0) & ctrl_interface_bank8_rdata_valid)) | ((roundrobin9_grant == 1'd0) & ctrl_interface_bank9_rdata_valid)) | ((roundrobin10_grant == 1'd0) & ctrl_interface_bank10_rdata_valid)) | ((roundrobin11_grant == 1'd0) & ctrl_interface_bank11_rdata_valid)) | ((roundrobin12_grant == 1'd0) & ctrl_interface_bank12_rdata_valid)) | ((roundrobin13_grant == 1'd0) & ctrl_interface_bank13_rdata_valid)) | ((roundrobin14_grant == 1'd0) & ctrl_interface_bank14_rdata_valid)) | ((roundrobin15_grant == 1'd0) & ctrl_interface_bank15_rdata_valid));
	new_master_rdata_valid1 <= new_master_rdata_valid0;
	new_master_rdata_valid2 <= new_master_rdata_valid1;
	new_master_rdata_valid3 <= new_master_rdata_valid2;
	new_master_rdata_valid4 <= new_master_rdata_valid3;
	new_master_rdata_valid5 <= new_master_rdata_valid4;
	new_master_rdata_valid6 <= new_master_rdata_valid5;
	new_master_rdata_valid7 <= new_master_rdata_valid6;
	new_master_rdata_valid8 <= new_master_rdata_valid7;
	if (write_w_buffer_queue) begin
		if ((~write_w_buffer_dequeue)) begin
			write_w_buffer_level2 <= (write_w_buffer_level2 + 1'd1);
		end
	end else begin
		if (write_w_buffer_dequeue) begin
			write_w_buffer_level2 <= (write_w_buffer_level2 - 1'd1);
		end
	end
	if ((write_w_buffer_accept & (~write_w_buffer_queue))) begin
		write_w_unclaimed <= (write_w_unclaimed + 1'd1);
	end else begin
		if (((~write_w_buffer_accept) & write_w_buffer_queue)) begin
			write_w_unclaimed <= (write_w_unclaimed - 1'd1);
		end
	end
	if (write_resp_queue) begin
		if ((~write_resp_dequeue)) begin
			write_resp_level <= (write_resp_level + 1'd1);
		end
	end else begin
		if (write_resp_dequeue) begin
			write_resp_level <= (write_resp_level - 1'd1);
		end
	end
	if (((~write_pipe_valid_source_valid) | write_pipe_valid_source_ready)) begin
		write_pipe_valid_source_valid <= write_pipe_valid_sink_valid;
		write_pipe_valid_source_first <= write_pipe_valid_sink_first;
		write_pipe_valid_source_last <= write_pipe_valid_sink_last;
		write_pipe_valid_source_payload_addr <= write_pipe_valid_sink_payload_addr;
		write_pipe_valid_source_payload_burst <= write_pipe_valid_sink_payload_burst;
		write_pipe_valid_source_payload_len <= write_pipe_valid_sink_payload_len;
		write_pipe_valid_source_payload_size <= write_pipe_valid_sink_payload_size;
		write_pipe_valid_source_payload_lock <= write_pipe_valid_sink_payload_lock;
		write_pipe_valid_source_payload_prot <= write_pipe_valid_sink_payload_prot;
		write_pipe_valid_source_payload_cache <= write_pipe_valid_sink_payload_cache;
		write_pipe_valid_source_payload_qos <= write_pipe_valid_sink_payload_qos;
		write_pipe_valid_source_payload_region <= write_pipe_valid_sink_payload_region;
		write_pipe_valid_source_param_id <= write_pipe_valid_sink_param_id;
		write_pipe_valid_source_param_dest <= write_pipe_valid_sink_param_dest;
		write_pipe_valid_source_param_user <= write_pipe_valid_sink_param_user;
	end
	if ((write_aw_valid & write_aw_ready)) begin
		if (write_aw_last) begin
			write_beat_count <= 1'd0;
			write_beat_offset <= 1'd0;
		end else begin
			write_beat_count <= (write_beat_count + 1'd1);
			if ((((write_source_source_payload_burst == 1'd1) & 1'd1) | ((write_source_source_payload_burst == 2'd2) & 1'd1))) begin
				write_beat_offset <= (write_beat_offset + $signed({1'd0, write_beat_size}));
			end
		end
		if (((write_source_source_payload_burst == 2'd2) & 1'd1)) begin
			if (((write_aw_payload_addr & write_beat_wrap) == write_beat_wrap)) begin
				write_beat_offset <= (write_beat_offset - $signed({1'd0, write_beat_wrap}));
			end
		end
	end
	if (write_w_buffer_syncfifo_re) begin
		write_w_buffer_readable <= 1'd1;
	end else begin
		if (write_w_buffer_re) begin
			write_w_buffer_readable <= 1'd0;
		end
	end
	if (((write_w_buffer_syncfifo_we & write_w_buffer_syncfifo_writable) & (~write_w_buffer_replace))) begin
		write_w_buffer_produce <= (write_w_buffer_produce + 1'd1);
	end
	if (write_w_buffer_do_read) begin
		write_w_buffer_consume <= (write_w_buffer_consume + 1'd1);
	end
	if (((write_w_buffer_syncfifo_we & write_w_buffer_syncfifo_writable) & (~write_w_buffer_replace))) begin
		if ((~write_w_buffer_do_read)) begin
			write_w_buffer_level0 <= (write_w_buffer_level0 + 1'd1);
		end
	end else begin
		if (write_w_buffer_do_read) begin
			write_w_buffer_level0 <= (write_w_buffer_level0 - 1'd1);
		end
	end
	if (((write_id_buffer_syncfifo_we & write_id_buffer_syncfifo_writable) & (~write_id_buffer_replace))) begin
		write_id_buffer_produce <= (write_id_buffer_produce + 1'd1);
	end
	if (write_id_buffer_do_read) begin
		write_id_buffer_consume <= (write_id_buffer_consume + 1'd1);
	end
	if (((write_id_buffer_syncfifo_we & write_id_buffer_syncfifo_writable) & (~write_id_buffer_replace))) begin
		if ((~write_id_buffer_do_read)) begin
			write_id_buffer_level <= (write_id_buffer_level + 1'd1);
		end
	end else begin
		if (write_id_buffer_do_read) begin
			write_id_buffer_level <= (write_id_buffer_level - 1'd1);
		end
	end
	if (((write_resp_buffer_syncfifo_we & write_resp_buffer_syncfifo_writable) & (~write_resp_buffer_replace))) begin
		write_resp_buffer_produce <= (write_resp_buffer_produce + 1'd1);
	end
	if (write_resp_buffer_do_read) begin
		write_resp_buffer_consume <= (write_resp_buffer_consume + 1'd1);
	end
	if (((write_resp_buffer_syncfifo_we & write_resp_buffer_syncfifo_writable) & (~write_resp_buffer_replace))) begin
		if ((~write_resp_buffer_do_read)) begin
			write_resp_buffer_level <= (write_resp_buffer_level + 1'd1);
		end
	end else begin
		if (write_resp_buffer_do_read) begin
			write_resp_buffer_level <= (write_resp_buffer_level - 1'd1);
		end
	end
	if (read_r_buffer_queue) begin
		if ((~read_r_buffer_dequeue)) begin
			read_r_buffer_level2 <= (read_r_buffer_level2 + 1'd1);
		end
	end else begin
		if (read_r_buffer_dequeue) begin
			read_r_buffer_level2 <= (read_r_buffer_level2 - 1'd1);
		end
	end
	if (((~read_pipe_valid_source_valid) | read_pipe_valid_source_ready)) begin
		read_pipe_valid_source_valid <= read_pipe_valid_sink_valid;
		read_pipe_valid_source_first <= read_pipe_valid_sink_first;
		read_pipe_valid_source_last <= read_pipe_valid_sink_last;
		read_pipe_valid_source_payload_addr <= read_pipe_valid_sink_payload_addr;
		read_pipe_valid_source_payload_burst <= read_pipe_valid_sink_payload_burst;
		read_pipe_valid_source_payload_len <= read_pipe_valid_sink_payload_len;
		read_pipe_valid_source_payload_size <= read_pipe_valid_sink_payload_size;
		read_pipe_valid_source_payload_lock <= read_pipe_valid_sink_payload_lock;
		read_pipe_valid_source_payload_prot <= read_pipe_valid_sink_payload_prot;
		read_pipe_valid_source_payload_cache <= read_pipe_valid_sink_payload_cache;
		read_pipe_valid_source_payload_qos <= read_pipe_valid_sink_payload_qos;
		read_pipe_valid_source_payload_region <= read_pipe_valid_sink_payload_region;
		read_pipe_valid_source_param_id <= read_pipe_valid_sink_param_id;
		read_pipe_valid_source_param_dest <= read_pipe_valid_sink_param_dest;
		read_pipe_valid_source_param_user <= read_pipe_valid_sink_param_user;
	end
	if ((read_ar_valid & read_ar_ready)) begin
		if (read_ar_last) begin
			read_beat_count <= 1'd0;
			read_beat_offset <= 1'd0;
		end else begin
			read_beat_count <= (read_beat_count + 1'd1);
			if ((((read_source_source_payload_burst == 1'd1) & 1'd1) | ((read_source_source_payload_burst == 2'd2) & 1'd1))) begin
				read_beat_offset <= (read_beat_offset + $signed({1'd0, read_beat_size}));
			end
		end
		if (((read_source_source_payload_burst == 2'd2) & 1'd1)) begin
			if (((read_ar_payload_addr & read_beat_wrap) == read_beat_wrap)) begin
				read_beat_offset <= (read_beat_offset - $signed({1'd0, read_beat_wrap}));
			end
		end
	end
	if (read_r_buffer_syncfifo_re) begin
		read_r_buffer_readable <= 1'd1;
	end else begin
		if (read_r_buffer_re) begin
			read_r_buffer_readable <= 1'd0;
		end
	end
	if (((read_r_buffer_syncfifo_we & read_r_buffer_syncfifo_writable) & (~read_r_buffer_replace))) begin
		read_r_buffer_produce <= (read_r_buffer_produce + 1'd1);
	end
	if (read_r_buffer_do_read) begin
		read_r_buffer_consume <= (read_r_buffer_consume + 1'd1);
	end
	if (((read_r_buffer_syncfifo_we & read_r_buffer_syncfifo_writable) & (~read_r_buffer_replace))) begin
		if ((~read_r_buffer_do_read)) begin
			read_r_buffer_level0 <= (read_r_buffer_level0 + 1'd1);
		end
	end else begin
		if (read_r_buffer_do_read) begin
			read_r_buffer_level0 <= (read_r_buffer_level0 - 1'd1);
		end
	end
	if (((read_id_buffer_syncfifo_we & read_id_buffer_syncfifo_writable) & (~read_id_buffer_replace))) begin
		read_id_buffer_produce <= (read_id_buffer_produce + 1'd1);
	end
	if (read_id_buffer_do_read) begin
		read_id_buffer_consume <= (read_id_buffer_consume + 1'd1);
	end
	if (((read_id_buffer_syncfifo_we & read_id_buffer_syncfifo_writable) & (~read_id_buffer_replace))) begin
		if ((~read_id_buffer_do_read)) begin
			read_id_buffer_level <= (read_id_buffer_level + 1'd1);
		end
	end else begin
		if (read_id_buffer_do_read) begin
			read_id_buffer_level <= (read_id_buffer_level - 1'd1);
		end
	end
	if (ce) begin
		case (grant)
			1'd0: begin
				if (request[1]) begin
					grant <= 1'd1;
				end
			end
			1'd1: begin
				if (request[0]) begin
					grant <= 1'd0;
				end
			end
		endcase
	end
	if (((wsel_syncfifo_we & wsel_syncfifo_writable) & (~wsel_replace))) begin
		if ((wsel_produce == 5'd16)) begin
			wsel_produce <= 1'd0;
		end else begin
			wsel_produce <= (wsel_produce + 1'd1);
		end
	end
	if (wsel_do_read) begin
		if ((wsel_consume == 5'd16)) begin
			wsel_consume <= 1'd0;
		end else begin
			wsel_consume <= (wsel_consume + 1'd1);
		end
	end
	if (((wsel_syncfifo_we & wsel_syncfifo_writable) & (~wsel_replace))) begin
		if ((~wsel_do_read)) begin
			wsel_level <= (wsel_level + 1'd1);
		end
	end else begin
		if (wsel_do_read) begin
			wsel_level <= (wsel_level - 1'd1);
		end
	end
	if (((rsel_syncfifo_we & rsel_syncfifo_writable) & (~rsel_replace))) begin
		if ((rsel_produce == 5'd16)) begin
			rsel_produce <= 1'd0;
		end else begin
			rsel_produce <= (rsel_produce + 1'd1);
		end
	end
	if (rsel_do_read) begin
		if ((rsel_consume == 5'd16)) begin
			rsel_consume <= 1'd0;
		end else begin
			rsel_consume <= (rsel_consume + 1'd1);
		end
	end
	if (((rsel_syncfifo_we & rsel_syncfifo_writable) & (~rsel_replace))) begin
		if ((~rsel_do_read)) begin
			rsel_level <= (rsel_level + 1'd1);
		end
	end else begin
		if (rsel_do_read) begin
			rsel_level <= (rsel_level - 1'd1);
		end
	end
	if (sys_rst) begin
		ctrl_dfi_p0_cas_n <= 1'd1;
		ctrl_dfi_p0_cs_n <= 1'd1;
		ctrl_dfi_p0_ras_n <= 1'd1;
		ctrl_dfi_p0_we_n <= 1'd1;
		ctrl_dfi_p0_wrdata_en <= 1'd0;
		ctrl_dfi_p0_rddata_en <= 1'd0;
		ctrl_dfi_p1_cas_n <= 1'd1;
		ctrl_dfi_p1_cs_n <= 1'd1;
		ctrl_dfi_p1_ras_n <= 1'd1;
		ctrl_dfi_p1_we_n <= 1'd1;
		ctrl_dfi_p1_wrdata_en <= 1'd0;
		ctrl_dfi_p1_rddata_en <= 1'd0;
		ctrl_dfi_p2_cas_n <= 1'd1;
		ctrl_dfi_p2_cs_n <= 1'd1;
		ctrl_dfi_p2_ras_n <= 1'd1;
		ctrl_dfi_p2_we_n <= 1'd1;
		ctrl_dfi_p2_wrdata_en <= 1'd0;
		ctrl_dfi_p2_rddata_en <= 1'd0;
		ctrl_dfi_p3_cas_n <= 1'd1;
		ctrl_dfi_p3_cs_n <= 1'd1;
		ctrl_dfi_p3_ras_n <= 1'd1;
		ctrl_dfi_p3_we_n <= 1'd1;
		ctrl_dfi_p3_wrdata_en <= 1'd0;
		ctrl_dfi_p3_rddata_en <= 1'd0;
		ctrl_wants_zqcs <= 1'd0;
		ctrl_timer_count1 <= 11'd1562;
		ctrl_postponer_req_o <= 1'd0;
		ctrl_postponer_count <= 1'd0;
		ctrl_sequencer_done1 <= 1'd0;
		ctrl_sequencer_trigger <= 7'd0;
		ctrl_sequencer_count <= 1'd0;
		ctrl_zqcs_timer_count1 <= 28'd199999999;
		ctrl_zqcs_executer_done <= 1'd0;
		ctrl_zqcs_executer_trigger <= 6'd0;
		ctrl_bankmachine0_level <= 4'd0;
		ctrl_bankmachine0_produce <= 3'd0;
		ctrl_bankmachine0_consume <= 3'd0;
		ctrl_bankmachine0_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine0_row_opened <= 1'd0;
		ctrl_bankmachine0_twtpcon_ready <= 1'd0;
		ctrl_bankmachine0_twtpcon_count <= 4'd0;
		ctrl_bankmachine0_trccon_ready <= 1'd0;
		ctrl_bankmachine0_trccon_count <= 4'd0;
		ctrl_bankmachine0_trascon_ready <= 1'd0;
		ctrl_bankmachine0_trascon_count <= 3'd0;
		ctrl_bankmachine0_trtpcon_ready <= 1'd0;
		ctrl_bankmachine0_trtpcon_count <= 2'd0;
		ctrl_bankmachine1_level <= 4'd0;
		ctrl_bankmachine1_produce <= 3'd0;
		ctrl_bankmachine1_consume <= 3'd0;
		ctrl_bankmachine1_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine1_row_opened <= 1'd0;
		ctrl_bankmachine1_twtpcon_ready <= 1'd0;
		ctrl_bankmachine1_twtpcon_count <= 4'd0;
		ctrl_bankmachine1_trccon_ready <= 1'd0;
		ctrl_bankmachine1_trccon_count <= 4'd0;
		ctrl_bankmachine1_trascon_ready <= 1'd0;
		ctrl_bankmachine1_trascon_count <= 3'd0;
		ctrl_bankmachine1_trtpcon_ready <= 1'd0;
		ctrl_bankmachine1_trtpcon_count <= 2'd0;
		ctrl_bankmachine2_level <= 4'd0;
		ctrl_bankmachine2_produce <= 3'd0;
		ctrl_bankmachine2_consume <= 3'd0;
		ctrl_bankmachine2_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine2_row_opened <= 1'd0;
		ctrl_bankmachine2_twtpcon_ready <= 1'd0;
		ctrl_bankmachine2_twtpcon_count <= 4'd0;
		ctrl_bankmachine2_trccon_ready <= 1'd0;
		ctrl_bankmachine2_trccon_count <= 4'd0;
		ctrl_bankmachine2_trascon_ready <= 1'd0;
		ctrl_bankmachine2_trascon_count <= 3'd0;
		ctrl_bankmachine2_trtpcon_ready <= 1'd0;
		ctrl_bankmachine2_trtpcon_count <= 2'd0;
		ctrl_bankmachine3_level <= 4'd0;
		ctrl_bankmachine3_produce <= 3'd0;
		ctrl_bankmachine3_consume <= 3'd0;
		ctrl_bankmachine3_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine3_row_opened <= 1'd0;
		ctrl_bankmachine3_twtpcon_ready <= 1'd0;
		ctrl_bankmachine3_twtpcon_count <= 4'd0;
		ctrl_bankmachine3_trccon_ready <= 1'd0;
		ctrl_bankmachine3_trccon_count <= 4'd0;
		ctrl_bankmachine3_trascon_ready <= 1'd0;
		ctrl_bankmachine3_trascon_count <= 3'd0;
		ctrl_bankmachine3_trtpcon_ready <= 1'd0;
		ctrl_bankmachine3_trtpcon_count <= 2'd0;
		ctrl_bankmachine4_level <= 4'd0;
		ctrl_bankmachine4_produce <= 3'd0;
		ctrl_bankmachine4_consume <= 3'd0;
		ctrl_bankmachine4_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine4_row_opened <= 1'd0;
		ctrl_bankmachine4_twtpcon_ready <= 1'd0;
		ctrl_bankmachine4_twtpcon_count <= 4'd0;
		ctrl_bankmachine4_trccon_ready <= 1'd0;
		ctrl_bankmachine4_trccon_count <= 4'd0;
		ctrl_bankmachine4_trascon_ready <= 1'd0;
		ctrl_bankmachine4_trascon_count <= 3'd0;
		ctrl_bankmachine4_trtpcon_ready <= 1'd0;
		ctrl_bankmachine4_trtpcon_count <= 2'd0;
		ctrl_bankmachine5_level <= 4'd0;
		ctrl_bankmachine5_produce <= 3'd0;
		ctrl_bankmachine5_consume <= 3'd0;
		ctrl_bankmachine5_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine5_row_opened <= 1'd0;
		ctrl_bankmachine5_twtpcon_ready <= 1'd0;
		ctrl_bankmachine5_twtpcon_count <= 4'd0;
		ctrl_bankmachine5_trccon_ready <= 1'd0;
		ctrl_bankmachine5_trccon_count <= 4'd0;
		ctrl_bankmachine5_trascon_ready <= 1'd0;
		ctrl_bankmachine5_trascon_count <= 3'd0;
		ctrl_bankmachine5_trtpcon_ready <= 1'd0;
		ctrl_bankmachine5_trtpcon_count <= 2'd0;
		ctrl_bankmachine6_level <= 4'd0;
		ctrl_bankmachine6_produce <= 3'd0;
		ctrl_bankmachine6_consume <= 3'd0;
		ctrl_bankmachine6_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine6_row_opened <= 1'd0;
		ctrl_bankmachine6_twtpcon_ready <= 1'd0;
		ctrl_bankmachine6_twtpcon_count <= 4'd0;
		ctrl_bankmachine6_trccon_ready <= 1'd0;
		ctrl_bankmachine6_trccon_count <= 4'd0;
		ctrl_bankmachine6_trascon_ready <= 1'd0;
		ctrl_bankmachine6_trascon_count <= 3'd0;
		ctrl_bankmachine6_trtpcon_ready <= 1'd0;
		ctrl_bankmachine6_trtpcon_count <= 2'd0;
		ctrl_bankmachine7_level <= 4'd0;
		ctrl_bankmachine7_produce <= 3'd0;
		ctrl_bankmachine7_consume <= 3'd0;
		ctrl_bankmachine7_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine7_row_opened <= 1'd0;
		ctrl_bankmachine7_twtpcon_ready <= 1'd0;
		ctrl_bankmachine7_twtpcon_count <= 4'd0;
		ctrl_bankmachine7_trccon_ready <= 1'd0;
		ctrl_bankmachine7_trccon_count <= 4'd0;
		ctrl_bankmachine7_trascon_ready <= 1'd0;
		ctrl_bankmachine7_trascon_count <= 3'd0;
		ctrl_bankmachine7_trtpcon_ready <= 1'd0;
		ctrl_bankmachine7_trtpcon_count <= 2'd0;
		ctrl_bankmachine8_level <= 4'd0;
		ctrl_bankmachine8_produce <= 3'd0;
		ctrl_bankmachine8_consume <= 3'd0;
		ctrl_bankmachine8_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine8_row_opened <= 1'd0;
		ctrl_bankmachine8_twtpcon_ready <= 1'd0;
		ctrl_bankmachine8_twtpcon_count <= 4'd0;
		ctrl_bankmachine8_trccon_ready <= 1'd0;
		ctrl_bankmachine8_trccon_count <= 4'd0;
		ctrl_bankmachine8_trascon_ready <= 1'd0;
		ctrl_bankmachine8_trascon_count <= 3'd0;
		ctrl_bankmachine8_trtpcon_ready <= 1'd0;
		ctrl_bankmachine8_trtpcon_count <= 2'd0;
		ctrl_bankmachine9_level <= 4'd0;
		ctrl_bankmachine9_produce <= 3'd0;
		ctrl_bankmachine9_consume <= 3'd0;
		ctrl_bankmachine9_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine9_row_opened <= 1'd0;
		ctrl_bankmachine9_twtpcon_ready <= 1'd0;
		ctrl_bankmachine9_twtpcon_count <= 4'd0;
		ctrl_bankmachine9_trccon_ready <= 1'd0;
		ctrl_bankmachine9_trccon_count <= 4'd0;
		ctrl_bankmachine9_trascon_ready <= 1'd0;
		ctrl_bankmachine9_trascon_count <= 3'd0;
		ctrl_bankmachine9_trtpcon_ready <= 1'd0;
		ctrl_bankmachine9_trtpcon_count <= 2'd0;
		ctrl_bankmachine10_level <= 4'd0;
		ctrl_bankmachine10_produce <= 3'd0;
		ctrl_bankmachine10_consume <= 3'd0;
		ctrl_bankmachine10_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine10_row_opened <= 1'd0;
		ctrl_bankmachine10_twtpcon_ready <= 1'd0;
		ctrl_bankmachine10_twtpcon_count <= 4'd0;
		ctrl_bankmachine10_trccon_ready <= 1'd0;
		ctrl_bankmachine10_trccon_count <= 4'd0;
		ctrl_bankmachine10_trascon_ready <= 1'd0;
		ctrl_bankmachine10_trascon_count <= 3'd0;
		ctrl_bankmachine10_trtpcon_ready <= 1'd0;
		ctrl_bankmachine10_trtpcon_count <= 2'd0;
		ctrl_bankmachine11_level <= 4'd0;
		ctrl_bankmachine11_produce <= 3'd0;
		ctrl_bankmachine11_consume <= 3'd0;
		ctrl_bankmachine11_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine11_row_opened <= 1'd0;
		ctrl_bankmachine11_twtpcon_ready <= 1'd0;
		ctrl_bankmachine11_twtpcon_count <= 4'd0;
		ctrl_bankmachine11_trccon_ready <= 1'd0;
		ctrl_bankmachine11_trccon_count <= 4'd0;
		ctrl_bankmachine11_trascon_ready <= 1'd0;
		ctrl_bankmachine11_trascon_count <= 3'd0;
		ctrl_bankmachine11_trtpcon_ready <= 1'd0;
		ctrl_bankmachine11_trtpcon_count <= 2'd0;
		ctrl_bankmachine12_level <= 4'd0;
		ctrl_bankmachine12_produce <= 3'd0;
		ctrl_bankmachine12_consume <= 3'd0;
		ctrl_bankmachine12_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine12_row_opened <= 1'd0;
		ctrl_bankmachine12_twtpcon_ready <= 1'd0;
		ctrl_bankmachine12_twtpcon_count <= 4'd0;
		ctrl_bankmachine12_trccon_ready <= 1'd0;
		ctrl_bankmachine12_trccon_count <= 4'd0;
		ctrl_bankmachine12_trascon_ready <= 1'd0;
		ctrl_bankmachine12_trascon_count <= 3'd0;
		ctrl_bankmachine12_trtpcon_ready <= 1'd0;
		ctrl_bankmachine12_trtpcon_count <= 2'd0;
		ctrl_bankmachine13_level <= 4'd0;
		ctrl_bankmachine13_produce <= 3'd0;
		ctrl_bankmachine13_consume <= 3'd0;
		ctrl_bankmachine13_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine13_row_opened <= 1'd0;
		ctrl_bankmachine13_twtpcon_ready <= 1'd0;
		ctrl_bankmachine13_twtpcon_count <= 4'd0;
		ctrl_bankmachine13_trccon_ready <= 1'd0;
		ctrl_bankmachine13_trccon_count <= 4'd0;
		ctrl_bankmachine13_trascon_ready <= 1'd0;
		ctrl_bankmachine13_trascon_count <= 3'd0;
		ctrl_bankmachine13_trtpcon_ready <= 1'd0;
		ctrl_bankmachine13_trtpcon_count <= 2'd0;
		ctrl_bankmachine14_level <= 4'd0;
		ctrl_bankmachine14_produce <= 3'd0;
		ctrl_bankmachine14_consume <= 3'd0;
		ctrl_bankmachine14_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine14_row_opened <= 1'd0;
		ctrl_bankmachine14_twtpcon_ready <= 1'd0;
		ctrl_bankmachine14_twtpcon_count <= 4'd0;
		ctrl_bankmachine14_trccon_ready <= 1'd0;
		ctrl_bankmachine14_trccon_count <= 4'd0;
		ctrl_bankmachine14_trascon_ready <= 1'd0;
		ctrl_bankmachine14_trascon_count <= 3'd0;
		ctrl_bankmachine14_trtpcon_ready <= 1'd0;
		ctrl_bankmachine14_trtpcon_count <= 2'd0;
		ctrl_bankmachine15_level <= 4'd0;
		ctrl_bankmachine15_produce <= 3'd0;
		ctrl_bankmachine15_consume <= 3'd0;
		ctrl_bankmachine15_pipe_valid_source_valid <= 1'd0;
		ctrl_bankmachine15_row_opened <= 1'd0;
		ctrl_bankmachine15_twtpcon_ready <= 1'd0;
		ctrl_bankmachine15_twtpcon_count <= 4'd0;
		ctrl_bankmachine15_trccon_ready <= 1'd0;
		ctrl_bankmachine15_trccon_count <= 4'd0;
		ctrl_bankmachine15_trascon_ready <= 1'd0;
		ctrl_bankmachine15_trascon_count <= 3'd0;
		ctrl_bankmachine15_trtpcon_ready <= 1'd0;
		ctrl_bankmachine15_trtpcon_count <= 2'd0;
		ctrl_choose_cmd_grant <= 4'd0;
		ctrl_choose_req_grant <= 4'd0;
		ctrl_trrdcon_ready <= 1'd0;
		ctrl_trrdcon_count <= 1'd0;
		ctrl_tfawcon_ready <= 1'd1;
		ctrl_tfawcon_self <= 4'd0;
		ctrl_tccdcon_ready <= 1'd0;
		ctrl_tccdcon_count <= 1'd0;
		ctrl_twtrcon_ready <= 1'd0;
		ctrl_twtrcon_count <= 3'd0;
		ctrl_time0 <= 6'd0;
		ctrl_time1 <= 5'd0;
		write_pipe_valid_source_valid <= 1'd0;
		write_beat_count <= 8'd0;
		write_beat_offset <= 13'sd0;
		write_w_buffer_readable <= 1'd0;
		write_w_buffer_level0 <= 5'd0;
		write_w_buffer_produce <= 4'd0;
		write_w_buffer_consume <= 4'd0;
		write_id_buffer_level <= 5'd0;
		write_id_buffer_produce <= 4'd0;
		write_id_buffer_consume <= 4'd0;
		write_resp_buffer_level <= 5'd0;
		write_resp_buffer_produce <= 4'd0;
		write_resp_buffer_consume <= 4'd0;
		write_w_buffer_level2 <= 5'd0;
		write_w_unclaimed <= 5'd0;
		write_resp_level <= 5'd0;
		read_pipe_valid_source_valid <= 1'd0;
		read_beat_count <= 8'd0;
		read_beat_offset <= 13'sd0;
		read_r_buffer_readable <= 1'd0;
		read_r_buffer_level0 <= 5'd0;
		read_r_buffer_produce <= 4'd0;
		read_r_buffer_consume <= 4'd0;
		read_r_buffer_level2 <= 5'd0;
		read_id_buffer_level <= 5'd0;
		read_id_buffer_produce <= 4'd0;
		read_id_buffer_consume <= 4'd0;
		grant <= 1'd0;
		wsel_level <= 5'd0;
		wsel_produce <= 5'd0;
		wsel_consume <= 5'd0;
		rsel_level <= 5'd0;
		rsel_produce <= 5'd0;
		rsel_consume <= 5'd0;
		refresher_state <= 2'd0;
		bankmachine0_state <= 4'd0;
		bankmachine1_state <= 4'd0;
		bankmachine2_state <= 4'd0;
		bankmachine3_state <= 4'd0;
		bankmachine4_state <= 4'd0;
		bankmachine5_state <= 4'd0;
		bankmachine6_state <= 4'd0;
		bankmachine7_state <= 4'd0;
		bankmachine8_state <= 4'd0;
		bankmachine9_state <= 4'd0;
		bankmachine10_state <= 4'd0;
		bankmachine11_state <= 4'd0;
		bankmachine12_state <= 4'd0;
		bankmachine13_state <= 4'd0;
		bankmachine14_state <= 4'd0;
		bankmachine15_state <= 4'd0;
		multiplexer_state <= 3'd0;
		new_master_wdata_ready0 <= 1'd0;
		new_master_wdata_ready1 <= 1'd0;
		new_master_wdata_ready2 <= 1'd0;
		new_master_rdata_valid0 <= 1'd0;
		new_master_rdata_valid1 <= 1'd0;
		new_master_rdata_valid2 <= 1'd0;
		new_master_rdata_valid3 <= 1'd0;
		new_master_rdata_valid4 <= 1'd0;
		new_master_rdata_valid5 <= 1'd0;
		new_master_rdata_valid6 <= 1'd0;
		new_master_rdata_valid7 <= 1'd0;
		new_master_rdata_valid8 <= 1'd0;
	end
end

reg [24:0] storage[0:7];
always @(posedge sys_clk) begin : mem_write_block
	if (ctrl_bankmachine0_wrport_we)
		storage[ctrl_bankmachine0_wrport_adr] <= ctrl_bankmachine0_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_1
end

assign ctrl_bankmachine0_rdport_dat_r = storage[ctrl_bankmachine0_rdport_adr];

reg [24:0] storage_1[0:7];
always @(posedge sys_clk) begin : mem_write_block_2
	if (ctrl_bankmachine1_wrport_we)
		storage_1[ctrl_bankmachine1_wrport_adr] <= ctrl_bankmachine1_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_3
end

assign ctrl_bankmachine1_rdport_dat_r = storage_1[ctrl_bankmachine1_rdport_adr];

reg [24:0] storage_2[0:7];
always @(posedge sys_clk) begin : mem_write_block_4
	if (ctrl_bankmachine2_wrport_we)
		storage_2[ctrl_bankmachine2_wrport_adr] <= ctrl_bankmachine2_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_5
end

assign ctrl_bankmachine2_rdport_dat_r = storage_2[ctrl_bankmachine2_rdport_adr];

reg [24:0] storage_3[0:7];
always @(posedge sys_clk) begin : mem_write_block_6
	if (ctrl_bankmachine3_wrport_we)
		storage_3[ctrl_bankmachine3_wrport_adr] <= ctrl_bankmachine3_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_7
end

assign ctrl_bankmachine3_rdport_dat_r = storage_3[ctrl_bankmachine3_rdport_adr];

reg [24:0] storage_4[0:7];
always @(posedge sys_clk) begin : mem_write_block_8
	if (ctrl_bankmachine4_wrport_we)
		storage_4[ctrl_bankmachine4_wrport_adr] <= ctrl_bankmachine4_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_9
end

assign ctrl_bankmachine4_rdport_dat_r = storage_4[ctrl_bankmachine4_rdport_adr];

reg [24:0] storage_5[0:7];
always @(posedge sys_clk) begin : mem_write_block_10
	if (ctrl_bankmachine5_wrport_we)
		storage_5[ctrl_bankmachine5_wrport_adr] <= ctrl_bankmachine5_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_11
end

assign ctrl_bankmachine5_rdport_dat_r = storage_5[ctrl_bankmachine5_rdport_adr];

reg [24:0] storage_6[0:7];
always @(posedge sys_clk) begin : mem_write_block_12
	if (ctrl_bankmachine6_wrport_we)
		storage_6[ctrl_bankmachine6_wrport_adr] <= ctrl_bankmachine6_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_13
end

assign ctrl_bankmachine6_rdport_dat_r = storage_6[ctrl_bankmachine6_rdport_adr];

reg [24:0] storage_7[0:7];
always @(posedge sys_clk) begin : mem_write_block_14
	if (ctrl_bankmachine7_wrport_we)
		storage_7[ctrl_bankmachine7_wrport_adr] <= ctrl_bankmachine7_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_15
end

assign ctrl_bankmachine7_rdport_dat_r = storage_7[ctrl_bankmachine7_rdport_adr];

reg [24:0] storage_8[0:7];
always @(posedge sys_clk) begin : mem_write_block_16
	if (ctrl_bankmachine8_wrport_we)
		storage_8[ctrl_bankmachine8_wrport_adr] <= ctrl_bankmachine8_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_17
end

assign ctrl_bankmachine8_rdport_dat_r = storage_8[ctrl_bankmachine8_rdport_adr];

reg [24:0] storage_9[0:7];
always @(posedge sys_clk) begin : mem_write_block_18
	if (ctrl_bankmachine9_wrport_we)
		storage_9[ctrl_bankmachine9_wrport_adr] <= ctrl_bankmachine9_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_19
end

assign ctrl_bankmachine9_rdport_dat_r = storage_9[ctrl_bankmachine9_rdport_adr];

reg [24:0] storage_10[0:7];
always @(posedge sys_clk) begin : mem_write_block_20
	if (ctrl_bankmachine10_wrport_we)
		storage_10[ctrl_bankmachine10_wrport_adr] <= ctrl_bankmachine10_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_21
end

assign ctrl_bankmachine10_rdport_dat_r = storage_10[ctrl_bankmachine10_rdport_adr];

reg [24:0] storage_11[0:7];
always @(posedge sys_clk) begin : mem_write_block_22
	if (ctrl_bankmachine11_wrport_we)
		storage_11[ctrl_bankmachine11_wrport_adr] <= ctrl_bankmachine11_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_23
end

assign ctrl_bankmachine11_rdport_dat_r = storage_11[ctrl_bankmachine11_rdport_adr];

reg [24:0] storage_12[0:7];
always @(posedge sys_clk) begin : mem_write_block_24
	if (ctrl_bankmachine12_wrport_we)
		storage_12[ctrl_bankmachine12_wrport_adr] <= ctrl_bankmachine12_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_25
end

assign ctrl_bankmachine12_rdport_dat_r = storage_12[ctrl_bankmachine12_rdport_adr];

reg [24:0] storage_13[0:7];
always @(posedge sys_clk) begin : mem_write_block_26
	if (ctrl_bankmachine13_wrport_we)
		storage_13[ctrl_bankmachine13_wrport_adr] <= ctrl_bankmachine13_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_27
end

assign ctrl_bankmachine13_rdport_dat_r = storage_13[ctrl_bankmachine13_rdport_adr];

reg [24:0] storage_14[0:7];
always @(posedge sys_clk) begin : mem_write_block_28
	if (ctrl_bankmachine14_wrport_we)
		storage_14[ctrl_bankmachine14_wrport_adr] <= ctrl_bankmachine14_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_29
end

assign ctrl_bankmachine14_rdport_dat_r = storage_14[ctrl_bankmachine14_rdport_adr];

reg [24:0] storage_15[0:7];
always @(posedge sys_clk) begin : mem_write_block_30
	if (ctrl_bankmachine15_wrport_we)
		storage_15[ctrl_bankmachine15_wrport_adr] <= ctrl_bankmachine15_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_31
end

assign ctrl_bankmachine15_rdport_dat_r = storage_15[ctrl_bankmachine15_rdport_adr];

reg [311:0] storage_16[0:15];
reg [311:0] memdat;
always @(posedge sys_clk) begin : mem_write_block_32
	if (write_w_buffer_wrport_we)
		storage_16[write_w_buffer_wrport_adr] <= write_w_buffer_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_33
	if (write_w_buffer_rdport_re)
		memdat <= storage_16[write_w_buffer_rdport_adr];
end

assign write_w_buffer_rdport_dat_r = memdat;

reg [21:0] storage_17[0:15];
always @(posedge sys_clk) begin : mem_write_block_34
	if (write_id_buffer_wrport_we)
		storage_17[write_id_buffer_wrport_adr] <= write_id_buffer_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_35
end

assign write_id_buffer_rdport_dat_r = storage_17[write_id_buffer_rdport_adr];

reg [23:0] storage_18[0:15];
always @(posedge sys_clk) begin : mem_write_block_36
	if (write_resp_buffer_wrport_we)
		storage_18[write_resp_buffer_wrport_adr] <= write_resp_buffer_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_37
end

assign write_resp_buffer_rdport_dat_r = storage_18[write_resp_buffer_rdport_adr];

reg [281:0] storage_19[0:15];
reg [281:0] memdat_1;
always @(posedge sys_clk) begin : mem_write_block_38
	if (read_r_buffer_wrport_we)
		storage_19[read_r_buffer_wrport_adr] <= read_r_buffer_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_39
	if (read_r_buffer_rdport_re)
		memdat_1 <= storage_19[read_r_buffer_rdport_adr];
end

assign read_r_buffer_rdport_dat_r = memdat_1;

reg [21:0] storage_20[0:15];
always @(posedge sys_clk) begin : mem_write_block_40
	if (read_id_buffer_wrport_we)
		storage_20[read_id_buffer_wrport_adr] <= read_id_buffer_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_41
end

assign read_id_buffer_rdport_dat_r = storage_20[read_id_buffer_rdport_adr];

reg [0:0] storage_21[0:16];
always @(posedge sys_clk) begin : mem_write_block_42
	if (wsel_wrport_we)
		storage_21[wsel_wrport_adr] <= wsel_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_43
end

assign wsel_rdport_dat_r = storage_21[wsel_rdport_adr];

reg [0:0] storage_22[0:16];
always @(posedge sys_clk) begin : mem_write_block_44
	if (rsel_wrport_we)
		storage_22[rsel_wrport_adr] <= rsel_wrport_dat_w;
end

always @(posedge sys_clk) begin : mem_write_block_45
end

assign rsel_rdport_dat_r = storage_22[rsel_rdport_adr];

endmodule
