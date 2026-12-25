// Both branches of the actual AXI adapter, with a common reference PHY.
`include "soc_ddr4_sim.sv"
`define SYNTHESIS
`include "soc_ddr4_sim.sv"
`include "soc_periph_hub.sv"

module bridge_tb;
  import soc_arch_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  initial begin
    repeat (16) @(negedge clk);
    rst_n = 1;
  end

  localparam int N = 256;
  int unsigned ar, aw, w, r, b, cycles, reads, writes, stalled;
  logic rready, bready;
  wire [511:0] sample;
  logic [511:0] rddata;
  logic [1:0] arready, awready, wready, rvalid, rlast, bvalid;
  logic [19:0] rid[2], bid[2];
  logic [255:0] rdata[2];
  logic [1:0] rresp[2], bresp[2];
  logic [63:0] nr[2], nw[2];
  `define AXI(i) \
    .clk, .rst_n, .s_axi_awvalid(rst_n && aw < N), .s_axi_wvalid(rst_n && w < 2*N), \
    .s_axi_awaddr(DRAM_BASE + aw*8192), .s_axi_awlen(1), .s_axi_awsize(5), \
    .s_axi_awburst(1), .s_axi_awid(aw), .s_axi_wlast(w[0]), \
    .s_axi_wdata({8{w+32'd1}}), .s_axi_wstrb(32'hfeff_ffff), \
    .s_axi_arvalid(rst_n && ar < N), .s_axi_araddr(DRAM_BASE + ar*8192 + 64), \
    .s_axi_arlen(1), .s_axi_arsize(5), .s_axi_arburst(1), .s_axi_arid(ar), \
    .s_axi_rready(rready), .s_axi_bready(bready), .s_axi_arready(arready[i]), \
    .s_axi_awready(awready[i]), .s_axi_wready(wready[i]), .s_axi_rvalid(rvalid[i]), \
    .s_axi_rlast(rlast[i]), .s_axi_rid(rid[i]), .s_axi_rdata(rdata[i]), \
    .s_axi_rresp(rresp[i]), .s_axi_bvalid(bvalid[i]), .s_axi_bid(bid[i]), \
    .s_axi_bresp(bresp[i]), .stat_mem_read_reqs(nr[i]), .stat_mem_write_reqs(nw[i])
  soc_ddr4_sim sim_adapter(`AXI(0));
  soc_ddr4_hw hw(`AXI(1), .dfi_rddata(rddata));
  assign sample = sim_adapter.mem.dfi_rddata;

  // Capture the reference command and read bus just before its falling-edge
  // clock generator advances. Hardware consumes the same step on the next rise.
  `define CMD(m) {m.dfi_address, m.dfi_bank, m.dfi_cas_n, m.dfi_ras_n, m.dfi_we_n, \
    m.dfi_cs_n, m.dfi_cke, m.dfi_odt, m.dfi_reset_n, m.dfi_wrdata, \
    m.dfi_wrdata_en, m.dfi_wrdata_mask, m.dfi_rddata_en}
  logic [60+16+7*4+512+4+64+4-1:0] cmd;
  always @(negedge clk) begin
    cmd <= `CMD(sim_adapter.mem);
    rddata <= sample;
    rready <= (cycles % 29) >= 11;
    bready <= (cycles % 17) >= 5;
  end
  always @(posedge clk) if (rst_n) begin
    cycles <= cycles + 1;
    assert (hw.dfi_ce == (cycles % `MEM_CONTROLLER_DIV == 1));
    if (hw.dfi_ce) begin
      assert (cmd === `CMD(hw)) else $fatal(1,"DFI mismatch at cycle %d",cycles);
      if (|hw.dfi_rddata_en) reads <= reads+1;
      if (|hw.dfi_wrdata_en) writes <= writes+1;
    end
    assert ({arready[0],awready[0],wready[0],rvalid[0],bvalid[0],nr[0],nw[0]} ===
            {arready[1],awready[1],wready[1],rvalid[1],bvalid[1],nr[1],nw[1]});
    if (arready[1] && ar<N) ar <= ar+1;
    if (awready[1] && aw<N) aw <= aw+1;
    if (wready[1] && w<2*N) w <= w+1;
    if (rvalid[1]) begin
      assert ({rid[0],rlast[0],rdata[0],rresp[0]} === {rid[1],rlast[1],rdata[1],rresp[1]});
      if (rready) r <= r+1;
      else stalled <= stalled+1;
    end
    if (bvalid[1]) begin
      assert ({bid[0],bresp[0]} === {bid[1],bresp[1]});
      if (bready) b <= b+1;
    end
    if (r == 2*N && b == N && reads == 2*N && writes == 2*N) begin
      assert (stalled > 0 && nr[1] == N && nw[1] == N && uart_done);
      $display("PASS cycles=%0d reads=%0d writes=%0d stalled_R=%0d UART=pass",cycles,reads,writes,stalled);
      $finish;
    end
    if (cycles > 100000) $fatal(1,"timeout ar=%d aw=%d w=%d r=%d b=%d reads=%0d writes=%0d",ar,aw,w,r,b,reads,writes);
  end

  logic uart_done, av, wv, tx_ready, tx_valid, wr, br, adr;
  logic [7:0] tx_data;
  logic [31:0] mask;
  soc_periph_hub hub(.clk, .rst_n, .s_axi_awaddr(UART_BASE+4), .s_axi_awvalid(av),
    .s_axi_awready(adr), .s_axi_wvalid(wv), .s_axi_wready(wr), .s_axi_wlast(1'b1),
    .s_axi_wdata(256'h4100000000), .s_axi_wstrb(mask), .s_axi_awlen(0),
    .s_axi_bready(1'b1), .s_axi_bvalid(br), .s_axi_arvalid(1'b0),
    .uart_tx_ready(tx_ready), .uart_tx_valid(tx_valid), .uart_tx_data(tx_data));
  initial begin
    wait (rst_n);
    @(negedge clk);
    av = 1;
    @(posedge clk); assert (adr);
    @(negedge clk); av = 0; wv = 1; mask = 16;
    repeat (8) begin
      @(posedge clk); assert (!wr && tx_valid && tx_data == 8'h41 && !br);
    end
    @(negedge clk); tx_ready = 1;
    @(posedge clk); assert (wr && tx_valid && tx_data == 8'h41);
    @(negedge clk); wv = 0; tx_ready = 0;
    @(posedge clk); assert (br && !tx_valid);
    @(negedge clk); av = 1;
    @(posedge clk); assert (adr);
    @(negedge clk); av = 0; wv = 1; mask = 1;
    @(posedge clk); assert (wr && !tx_valid);
    @(negedge clk); wv = 0;
    @(posedge clk); assert (br && !tx_valid);
    uart_done = 1;
  end
endmodule
