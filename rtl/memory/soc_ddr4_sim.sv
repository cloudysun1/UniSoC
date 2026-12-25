// Capture AXI requests on the selected SoC edge. The DPI simulation
// advances the memory clock half a cycle later. The synchronous hardware
// advances the controller on the next rising edge using a clock enable.
`include "ddr_params.svh"
`ifdef SYNTHESIS
module soc_ddr4_hw #(parameter int AXI_ID_W=20) (
  `include "soc_dfi_ports.svh"
`else
module soc_ddr4_sim #(parameter int AXI_ID_W=20) (
`endif
  input  logic clk,
  input  logic rst_n,

  // AXI4 Slave interface (256-bit)
  input  logic                s_axi_awvalid,
  output logic                s_axi_awready,
  input  logic [63:0]         s_axi_awaddr,
  input  logic [AXI_ID_W-1:0] s_axi_awid,
  input  logic [7:0]          s_axi_awlen,
  input  logic [2:0]          s_axi_awsize,
  input  logic [1:0]          s_axi_awburst,

  input  logic                s_axi_wvalid,
  output logic                s_axi_wready,
  input  logic [255:0]        s_axi_wdata,
  input  logic [31:0]         s_axi_wstrb,
  input  logic                s_axi_wlast,

  output logic                s_axi_bvalid,
  input  logic                s_axi_bready,
  output logic [AXI_ID_W-1:0] s_axi_bid,
  output logic [1:0]          s_axi_bresp,

  input  logic                s_axi_arvalid,
  output logic                s_axi_arready,
  input  logic [63:0]         s_axi_araddr,
  input  logic [AXI_ID_W-1:0] s_axi_arid,
  input  logic [7:0]          s_axi_arlen,
  input  logic [2:0]          s_axi_arsize,
  input  logic [1:0]          s_axi_arburst,

  output logic                s_axi_rvalid,
  input  logic                s_axi_rready,
  output logic [255:0]        s_axi_rdata,
  output logic                s_axi_rlast,
  output logic [AXI_ID_W-1:0] s_axi_rid,
  output logic [1:0]          s_axi_rresp,

  output logic [63:0]         stat_mem_read_reqs,
  output logic [63:0]         stat_mem_write_reqs
);
  localparam int DIV = `MEM_CONTROLLER_DIV;
  logic [$clog2(DIV)-1:0] phase;
  wire fire = phase == 0;
  logic tick;
`ifndef SYNTHESIS
  logic mclk = 0;
  always_ff @(negedge clk) mclk <= rst_n ? tick : !mclk;
`endif
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      phase <= 0;
      tick <= 0;
      stat_mem_read_reqs <= 0;
      stat_mem_write_reqs <= 0;
    end else begin
      phase <= phase==DIV-1 ? 0 : phase+1'b1;
      tick <= fire;
      if (s_axi_arvalid && s_axi_arready) stat_mem_read_reqs <= stat_mem_read_reqs + 1;
      if (s_axi_awvalid && s_axi_awready) stat_mem_write_reqs <= stat_mem_write_reqs + 1;
    end
  end
`ifndef SYNTHESIS
  wire refresh, read_cmd, write_cmd, activate, precharge;
`endif
  logic  awvalid;
  always_ff @(posedge clk) if (fire) awvalid <= s_axi_awvalid;
  logic  awready;
  assign s_axi_awready = fire && awready;
  logic [63:0] awaddr;
  always_ff @(posedge clk) if (fire) awaddr <= s_axi_awaddr;
  logic [AXI_ID_W-1:0] awid;
  always_ff @(posedge clk) if (fire) awid <= s_axi_awid;
  logic [7:0] awlen;
  always_ff @(posedge clk) if (fire) awlen <= s_axi_awlen;
  logic [2:0] awsize;
  always_ff @(posedge clk) if (fire) awsize <= s_axi_awsize;
  logic [1:0] awburst;
  always_ff @(posedge clk) if (fire) awburst <= s_axi_awburst;
  logic  wvalid;
  always_ff @(posedge clk) if (fire) wvalid <= s_axi_wvalid;
  logic  wready;
  assign s_axi_wready = fire && wready;
  logic [255:0] wdata;
  always_ff @(posedge clk) if (fire) wdata <= s_axi_wdata;
  logic [31:0] wstrb;
  always_ff @(posedge clk) if (fire) wstrb <= s_axi_wstrb;
  logic  wlast;
  always_ff @(posedge clk) if (fire) wlast <= s_axi_wlast;
  logic  bvalid;
  always_ff @(posedge clk) begin
    if (!rst_n) s_axi_bvalid <= 0;
    else if (s_axi_bvalid && s_axi_bready) s_axi_bvalid <= 0;
    else if (fire && !s_axi_bvalid) s_axi_bvalid <= bvalid;
  end
  logic  bready;
  always_ff @(posedge clk) if (fire) bready <= !s_axi_bvalid;
  logic [AXI_ID_W-1:0] bid;
  always_ff @(posedge clk) if (fire && !s_axi_bvalid) s_axi_bid <= bid;
  logic [1:0] bresp;
  always_ff @(posedge clk) if (fire && !s_axi_bvalid) s_axi_bresp <= bresp;
  logic  arvalid;
  always_ff @(posedge clk) if (fire) arvalid <= s_axi_arvalid;
  logic  arready;
  assign s_axi_arready = fire && arready;
  logic [63:0] araddr;
  always_ff @(posedge clk) if (fire) araddr <= s_axi_araddr;
  logic [AXI_ID_W-1:0] arid;
  always_ff @(posedge clk) if (fire) arid <= s_axi_arid;
  logic [7:0] arlen;
  always_ff @(posedge clk) if (fire) arlen <= s_axi_arlen;
  logic [2:0] arsize;
  always_ff @(posedge clk) if (fire) arsize <= s_axi_arsize;
  logic [1:0] arburst;
  always_ff @(posedge clk) if (fire) arburst <= s_axi_arburst;
  logic  rvalid;
  always_ff @(posedge clk) begin
    if (!rst_n) s_axi_rvalid <= 0;
    else if (s_axi_rvalid && s_axi_rready) s_axi_rvalid <= 0;
    else if (fire && !s_axi_rvalid) s_axi_rvalid <= rvalid;
  end
  logic  rready;
  always_ff @(posedge clk) if (fire) rready <= !s_axi_rvalid;
  logic [255:0] rdata;
  always_ff @(posedge clk) if (fire && !s_axi_rvalid) s_axi_rdata <= rdata;
  logic  rlast;
  always_ff @(posedge clk) if (fire && !s_axi_rvalid) s_axi_rlast <= rlast;
  logic [AXI_ID_W-1:0] rid;
  always_ff @(posedge clk) if (fire && !s_axi_rvalid) s_axi_rid <= rid;
  logic [1:0] rresp;
  always_ff @(posedge clk) if (fire && !s_axi_rvalid) s_axi_rresp <= rresp;
`ifdef SYNTHESIS
  // Same admission limit as ddr4_sim, counted in controller cycles.
  localparam int LIMIT = `MEM_MAX_OUTSTANDING;
  logic [$clog2(LIMIT+1)-1:0] nr, nw;
  wire ar_space = nr < LIMIT;
  wire aw_space = nw < LIMIT;
  wire int_arready, int_awready;
  assign arready = ar_space && int_arready;
  assign awready = aw_space && int_awready;
  assign dfi_ce = rst_n && tick;
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      nr <= '0;
      nw <= '0;
    end else if (tick) begin
      nr <= nr + (arvalid && arready) - (rvalid && rready && rlast);
      nw <= nw + (awvalid && awready) - (bvalid && bready);
    end
  end
  LiteDDR4_ce ctrl(.sys_clk(clk), .sys_rst(!rst_n), .sys_ce(tick || !rst_n),
                   .arvalid(arvalid && ar_space), .awvalid(awvalid && aw_space),
                   .arready(int_arready), .awready(int_awready), .*);
`else
  ddr4_sim mem(.sys_clk(mclk), .sys_rst(!rst_n), .*);
`endif
endmodule
