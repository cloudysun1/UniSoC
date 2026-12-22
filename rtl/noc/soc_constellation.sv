// AXI endpoints of the Constellation NoC
// Nodes:
//   (0,0) id=0: XiangShan CPU Initiator NI
//   (1,0) id=1: Vortex GPU Initiator NI + Vortex MMIO Target NI
//   (0,1) id=2: SoC Peripheral & Telemetry Hub Target NI
//   (1,1) id=3: Shared Main Memory Controller Target NI
module soc_constellation
  import soc_arch_pkg::*;
  import soc_noc_pkg::*;
#(
  parameter int unsigned MST_ID_W = 16,
  parameter int unsigned SLV_ID_W = 20
) (
  input  logic clk,
  input  logic rst_n,

  // ---------------- Initiator Node (0,0): XiangShan CPU ----------------
  input  logic                xs_awvalid,
  output logic                xs_awready,
  input  logic [63:0]         xs_awaddr,
  input  logic [MST_ID_W-1:0] xs_awid,
  input  logic [7:0]          xs_awlen,
  input  logic [2:0]          xs_awsize,
  input  logic [1:0]          xs_awburst,
  input  logic                xs_wvalid,
  output logic                xs_wready,
  input  logic [255:0]        xs_wdata,
  input  logic [31:0]         xs_wstrb,
  input  logic                xs_wlast,
  output logic                xs_bvalid,
  input  logic                xs_bready,
  output logic [MST_ID_W-1:0] xs_bid,
  output logic [1:0]          xs_bresp,
  input  logic                xs_arvalid,
  output logic                xs_arready,
  input  logic [63:0]         xs_araddr,
  input  logic [MST_ID_W-1:0] xs_arid,
  input  logic [7:0]          xs_arlen,
  input  logic [2:0]          xs_arsize,
  input  logic [1:0]          xs_arburst,
  output logic                xs_rvalid,
  input  logic                xs_rready,
  output logic [255:0]        xs_rdata,
  output logic                xs_rlast,
  output logic [MST_ID_W-1:0] xs_rid,
  output logic [1:0]          xs_rresp,

  // ---------------- Initiator Node (1,0): Vortex GPU Master ------------
  input  logic                vx_m_awvalid,
  output logic                vx_m_awready,
  input  logic [63:0]         vx_m_awaddr,
  input  logic [MST_ID_W-1:0] vx_m_awid,
  input  logic [7:0]          vx_m_awlen,
  input  logic [2:0]          vx_m_awsize,
  input  logic [1:0]          vx_m_awburst,
  input  logic                vx_m_wvalid,
  output logic                vx_m_wready,
  input  logic [255:0]        vx_m_wdata,
  input  logic [31:0]         vx_m_wstrb,
  input  logic                vx_m_wlast,
  output logic                vx_m_bvalid,
  input  logic                vx_m_bready,
  output logic [MST_ID_W-1:0] vx_m_bid,
  output logic [1:0]          vx_m_bresp,
  input  logic                vx_m_arvalid,
  output logic                vx_m_arready,
  input  logic [63:0]         vx_m_araddr,
  input  logic [MST_ID_W-1:0] vx_m_arid,
  input  logic [7:0]          vx_m_arlen,
  input  logic [2:0]          vx_m_arsize,
  input  logic [1:0]          vx_m_arburst,
  output logic                vx_m_rvalid,
  input  logic                vx_m_rready,
  output logic [255:0]        vx_m_rdata,
  output logic                vx_m_rlast,
  output logic [MST_ID_W-1:0] vx_m_rid,
  output logic [1:0]          vx_m_rresp,

  // ---------------- Target Node (1,0): Vortex MMIO Slave ---------------
  output logic                vx_s_awvalid,
  input  logic                vx_s_awready,
  output logic [63:0]         vx_s_awaddr,
  output logic [SLV_ID_W-1:0] vx_s_awid,
  output logic [7:0]          vx_s_awlen,
  output logic [2:0]          vx_s_awsize,
  output logic [1:0]          vx_s_awburst,
  output logic                vx_s_wvalid,
  input  logic                vx_s_wready,
  output logic [255:0]        vx_s_wdata,
  output logic [31:0]         vx_s_wstrb,
  output logic                vx_s_wlast,
  input  logic                vx_s_bvalid,
  output logic                vx_s_bready,
  input  logic [SLV_ID_W-1:0] vx_s_bid,
  input  logic [1:0]          vx_s_bresp,
  output logic                vx_s_arvalid,
  input  logic                vx_s_arready,
  output logic [63:0]         vx_s_araddr,
  output logic [SLV_ID_W-1:0] vx_s_arid,
  output logic [7:0]          vx_s_arlen,
  output logic [2:0]          vx_s_arsize,
  output logic [1:0]          vx_s_arburst,
  input  logic                vx_s_rvalid,
  output logic                vx_s_rready,
  input  logic [255:0]        vx_s_rdata,
  input  logic                vx_s_rlast,
  input  logic [SLV_ID_W-1:0] vx_s_rid,
  input  logic [1:0]          vx_s_rresp,

  // ---------------- Target Node (0,1): Periph & Telemetry Hub ----------
  output logic                periph_awvalid,
  input  logic                periph_awready,
  output logic [63:0]         periph_awaddr,
  output logic [SLV_ID_W-1:0] periph_awid,
  output logic [7:0]          periph_awlen,
  output logic [2:0]          periph_awsize,
  output logic [1:0]          periph_awburst,
  output logic                periph_wvalid,
  input  logic                periph_wready,
  output logic [255:0]        periph_wdata,
  output logic [31:0]         periph_wstrb,
  output logic                periph_wlast,
  input  logic                periph_bvalid,
  output logic                periph_bready,
  input  logic [SLV_ID_W-1:0] periph_bid,
  input  logic [1:0]          periph_bresp,
  output logic                periph_arvalid,
  input  logic                periph_arready,
  output logic [63:0]         periph_araddr,
  output logic [SLV_ID_W-1:0] periph_arid,
  output logic [7:0]          periph_arlen,
  output logic [2:0]          periph_arsize,
  output logic [1:0]          periph_arburst,
  input  logic                periph_rvalid,
  output logic                periph_rready,
  input  logic [255:0]        periph_rdata,
  input  logic                periph_rlast,
  input  logic [SLV_ID_W-1:0] periph_rid,
  input  logic [1:0]          periph_rresp,

  // ---------------- Target Node (1,1): Shared DRAM Controller ----------
  output logic                dram_awvalid,
  input  logic                dram_awready,
  output logic [63:0]         dram_awaddr,
  output logic [SLV_ID_W-1:0] dram_awid,
  output logic [7:0]          dram_awlen,
  output logic [2:0]          dram_awsize,
  output logic [1:0]          dram_awburst,
  output logic                dram_wvalid,
  input  logic                dram_wready,
  output logic [255:0]        dram_wdata,
  output logic [31:0]         dram_wstrb,
  output logic                dram_wlast,
  input  logic                dram_bvalid,
  output logic                dram_bready,
  input  logic [SLV_ID_W-1:0] dram_bid,
  input  logic [1:0]          dram_bresp,
  output logic                dram_arvalid,
  input  logic                dram_arready,
  output logic [63:0]         dram_araddr,
  output logic [SLV_ID_W-1:0] dram_arid,
  output logic [7:0]          dram_arlen,
  output logic [2:0]          dram_arsize,
  output logic [1:0]          dram_arburst,
  input  logic                dram_rvalid,
  output logic                dram_rready,
  input  logic [255:0]        dram_rdata,
  input  logic                dram_rlast,
  input  logic [SLV_ID_W-1:0] dram_rid,
  input  logic [1:0]          dram_rresp,

  // Telemetry outputs per router index r = y*2 + x (0..3)
  output logic [63:0]         stat_vn_req_flits   [4],
  output logic [63:0]         stat_vn_rsp_flits   [4],
  output logic [63:0]         stat_stall_cycles   [4],
  output logic [63:0]         stat_pkt_injected   [4]
);
  // Terminals 0/1 inject requests, 2/3/4 inject responses.
  noc_flit_t tx_flit [5], rx_flit [5];
  logic [4:0] tx_valid, tx_ready, rx_valid, rx_ready;
  logic [2:0] dest [5];
  for (genvar i = 0; i < 5; i++) begin : g_dest
    if (i < 2)
      assign dest[i] = tx_flit[i].dst_y[0] ? (tx_flit[i].dst_x[0] ? 4 : 3) : 2;
    else
      assign dest[i] = {2'b0, tx_flit[i].dst_x[0]};
  end

  // ---------------- NIs ----------------
  // (0,0): XS Initiator
  soc_axi_ni_mst #(.SRC_X(2'd0), .SRC_Y(2'd0), .AXI_ID_W(MST_ID_W)) u_ni_xs (
    .clk(clk), .rst_n(rst_n),
    .s_axi_awvalid(xs_awvalid), .s_axi_awready(xs_awready), .s_axi_awaddr(xs_awaddr),
    .s_axi_awid(xs_awid), .s_axi_awlen(xs_awlen), .s_axi_awsize(xs_awsize), .s_axi_awburst(xs_awburst),
    .s_axi_wvalid(xs_wvalid), .s_axi_wready(xs_wready), .s_axi_wdata(xs_wdata), .s_axi_wstrb(xs_wstrb), .s_axi_wlast(xs_wlast),
    .s_axi_bvalid(xs_bvalid), .s_axi_bready(xs_bready), .s_axi_bid(xs_bid), .s_axi_bresp(xs_bresp),
    .s_axi_arvalid(xs_arvalid), .s_axi_arready(xs_arready), .s_axi_araddr(xs_araddr),
    .s_axi_arid(xs_arid), .s_axi_arlen(xs_arlen), .s_axi_arsize(xs_arsize), .s_axi_arburst(xs_arburst),
    .s_axi_rvalid(xs_rvalid), .s_axi_rready(xs_rready), .s_axi_rdata(xs_rdata), .s_axi_rlast(xs_rlast), .s_axi_rid(xs_rid), .s_axi_rresp(xs_rresp),
    .req_out_valid(tx_valid[0]), .req_out_ready(tx_ready[0]), .req_out_flit(tx_flit[0]),
    .rsp_in_valid(rx_valid[0]), .rsp_in_ready(rx_ready[0]), .rsp_in_flit(rx_flit[0])
  );

  // (1,0): Vortex Initiator + Vortex MMIO Target
  soc_axi_ni_mst #(.SRC_X(2'd1), .SRC_Y(2'd0), .AXI_ID_W(MST_ID_W)) u_ni_vx_mst (
    .clk(clk), .rst_n(rst_n),
    .s_axi_awvalid(vx_m_awvalid), .s_axi_awready(vx_m_awready), .s_axi_awaddr(vx_m_awaddr),
    .s_axi_awid(vx_m_awid), .s_axi_awlen(vx_m_awlen), .s_axi_awsize(vx_m_awsize), .s_axi_awburst(vx_m_awburst),
    .s_axi_wvalid(vx_m_wvalid), .s_axi_wready(vx_m_wready), .s_axi_wdata(vx_m_wdata), .s_axi_wstrb(vx_m_wstrb), .s_axi_wlast(vx_m_wlast),
    .s_axi_bvalid(vx_m_bvalid), .s_axi_bready(vx_m_bready), .s_axi_bid(vx_m_bid), .s_axi_bresp(vx_m_bresp),
    .s_axi_arvalid(vx_m_arvalid), .s_axi_arready(vx_m_arready), .s_axi_araddr(vx_m_araddr),
    .s_axi_arid(vx_m_arid), .s_axi_arlen(vx_m_arlen), .s_axi_arsize(vx_m_arsize), .s_axi_arburst(vx_m_arburst),
    .s_axi_rvalid(vx_m_rvalid), .s_axi_rready(vx_m_rready), .s_axi_rdata(vx_m_rdata), .s_axi_rlast(vx_m_rlast), .s_axi_rid(vx_m_rid), .s_axi_rresp(vx_m_rresp),
    .req_out_valid(tx_valid[1]), .req_out_ready(tx_ready[1]), .req_out_flit(tx_flit[1]),
    .rsp_in_valid(rx_valid[1]), .rsp_in_ready(rx_ready[1]), .rsp_in_flit(rx_flit[1])
  );
  soc_axi_ni_slv #(.DST_X(2'd1), .DST_Y(2'd0), .SLV_ID_W(SLV_ID_W)) u_ni_vx_slv (
    .clk(clk), .rst_n(rst_n),
    .req_in_valid(rx_valid[2]), .req_in_ready(rx_ready[2]), .req_in_flit(rx_flit[2]),
    .rsp_out_valid(tx_valid[2]), .rsp_out_ready(tx_ready[2]), .rsp_out_flit(tx_flit[2]),
    .m_axi_awvalid(vx_s_awvalid), .m_axi_awready(vx_s_awready), .m_axi_awaddr(vx_s_awaddr),
    .m_axi_awid(vx_s_awid), .m_axi_awlen(vx_s_awlen), .m_axi_awsize(vx_s_awsize), .m_axi_awburst(vx_s_awburst),
    .m_axi_wvalid(vx_s_wvalid), .m_axi_wready(vx_s_wready), .m_axi_wdata(vx_s_wdata), .m_axi_wstrb(vx_s_wstrb), .m_axi_wlast(vx_s_wlast),
    .m_axi_bvalid(vx_s_bvalid), .m_axi_bready(vx_s_bready), .m_axi_bid(vx_s_bid), .m_axi_bresp(vx_s_bresp),
    .m_axi_arvalid(vx_s_arvalid), .m_axi_arready(vx_s_arready), .m_axi_araddr(vx_s_araddr),
    .m_axi_arid(vx_s_arid), .m_axi_arlen(vx_s_arlen), .m_axi_arsize(vx_s_arsize), .m_axi_arburst(vx_s_arburst),
    .m_axi_rvalid(vx_s_rvalid), .m_axi_rready(vx_s_rready), .m_axi_rdata(vx_s_rdata), .m_axi_rlast(vx_s_rlast), .m_axi_rid(vx_s_rid), .m_axi_rresp(vx_s_rresp)
  );

  // (0,1): Periph Hub Target
  soc_axi_ni_slv #(.DST_X(2'd0), .DST_Y(2'd1), .SLV_ID_W(SLV_ID_W)) u_ni_periph (
    .clk(clk), .rst_n(rst_n),
    .req_in_valid(rx_valid[3]), .req_in_ready(rx_ready[3]), .req_in_flit(rx_flit[3]),
    .rsp_out_valid(tx_valid[3]), .rsp_out_ready(tx_ready[3]), .rsp_out_flit(tx_flit[3]),
    .m_axi_awvalid(periph_awvalid), .m_axi_awready(periph_awready), .m_axi_awaddr(periph_awaddr),
    .m_axi_awid(periph_awid), .m_axi_awlen(periph_awlen), .m_axi_awsize(periph_awsize), .m_axi_awburst(periph_awburst),
    .m_axi_wvalid(periph_wvalid), .m_axi_wready(periph_wready), .m_axi_wdata(periph_wdata), .m_axi_wstrb(periph_wstrb), .m_axi_wlast(periph_wlast),
    .m_axi_bvalid(periph_bvalid), .m_axi_bready(periph_bready), .m_axi_bid(periph_bid), .m_axi_bresp(periph_bresp),
    .m_axi_arvalid(periph_arvalid), .m_axi_arready(periph_arready), .m_axi_araddr(periph_araddr),
    .m_axi_arid(periph_arid), .m_axi_arlen(periph_arlen), .m_axi_arsize(periph_arsize), .m_axi_arburst(periph_arburst),
    .m_axi_rvalid(periph_rvalid), .m_axi_rready(periph_rready), .m_axi_rdata(periph_rdata), .m_axi_rlast(periph_rlast), .m_axi_rid(periph_rid), .m_axi_rresp(periph_rresp)
  );

  // (1,1): DRAM Target
  soc_axi_ni_slv #(.DST_X(2'd1), .DST_Y(2'd1), .SLV_ID_W(SLV_ID_W)) u_ni_dram (
    .clk(clk), .rst_n(rst_n),
    .req_in_valid(rx_valid[4]), .req_in_ready(rx_ready[4]), .req_in_flit(rx_flit[4]),
    .rsp_out_valid(tx_valid[4]), .rsp_out_ready(tx_ready[4]), .rsp_out_flit(tx_flit[4]),
    .m_axi_awvalid(dram_awvalid), .m_axi_awready(dram_awready), .m_axi_awaddr(dram_awaddr),
    .m_axi_awid(dram_awid), .m_axi_awlen(dram_awlen), .m_axi_awsize(dram_awsize), .m_axi_awburst(dram_awburst),
    .m_axi_wvalid(dram_wvalid), .m_axi_wready(dram_wready), .m_axi_wdata(dram_wdata), .m_axi_wstrb(dram_wstrb), .m_axi_wlast(dram_wlast),
    .m_axi_bvalid(dram_bvalid), .m_axi_bready(dram_bready), .m_axi_bid(dram_bid), .m_axi_bresp(dram_bresp),
    .m_axi_arvalid(dram_arvalid), .m_axi_arready(dram_arready), .m_axi_araddr(dram_araddr),
    .m_axi_arid(dram_arid), .m_axi_arlen(dram_arlen), .m_axi_arsize(dram_arsize), .m_axi_arburst(dram_arburst),
    .m_axi_rvalid(dram_rvalid), .m_axi_rready(dram_rready), .m_axi_rdata(dram_rdata), .m_axi_rlast(dram_rlast), .m_axi_rid(dram_rid), .m_axi_rresp(dram_rresp)
  );

  // All terminal payloads preserve AXI ID, byte strobes and packet framing.
`define TERMINAL(N) \
    .io_ingress_``N``_flit_valid(tx_valid[N]), \
    .io_ingress_``N``_flit_ready(tx_ready[N]), \
    .io_ingress_``N``_flit_bits_payload(tx_flit[N]), \
    .io_ingress_``N``_flit_bits_head(tx_flit[N].head), \
    .io_ingress_``N``_flit_bits_tail(tx_flit[N].tail), \
    .io_ingress_``N``_flit_bits_egress_id(dest[N]), \
    .io_egress_``N``_flit_valid(rx_valid[N]), \
    .io_egress_``N``_flit_ready(rx_ready[N]), \
    .io_egress_``N``_flit_bits_payload(rx_flit[N]), \
    .io_egress_``N``_flit_bits_head(), \
    .io_egress_``N``_flit_bits_tail(), \
    .io_egress_``N``_flit_bits_ingress_id()

  Constellation_NoC fabric (
    .clock(clk), .reset(!rst_n),
    .io_router_clocks_0_clock(clk), .io_router_clocks_0_reset(!rst_n),
    .io_router_clocks_1_clock(clk), .io_router_clocks_1_reset(!rst_n),
    .io_router_clocks_2_clock(clk), .io_router_clocks_2_reset(!rst_n),
    .io_router_clocks_3_clock(clk), .io_router_clocks_3_reset(!rst_n),
    `TERMINAL(0), `TERMINAL(1), `TERMINAL(2), `TERMINAL(3), `TERMINAL(4)
  );
`undef TERMINAL

  // Count terminal handshakes. A blocked terminal contributes one stall per cycle.
  for (genvar r = 0; r < 4; r++) begin : g_stat
    wire req = (r < 2) && tx_valid[r] && tx_ready[r];
    wire rsp = (r > 0) && tx_valid[r+1] && tx_ready[r+1];
    wire req_stall = (r < 2) && tx_valid[r] && !tx_ready[r];
    wire rsp_stall = (r > 0) && tx_valid[r+1] && !tx_ready[r+1];
    always_ff @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        stat_vn_req_flits[r] <= 0;
        stat_vn_rsp_flits[r] <= 0;
        stat_stall_cycles[r] <= 0;
        stat_pkt_injected[r] <= 0;
      end else begin
        stat_vn_req_flits[r] <= stat_vn_req_flits[r] + req;
        stat_vn_rsp_flits[r] <= stat_vn_rsp_flits[r] + rsp;
        stat_stall_cycles[r] <= stat_stall_cycles[r] + req_stall + rsp_stall;
        stat_pkt_injected[r] <= stat_pkt_injected[r] +
            (req && tx_flit[r].head) + (rsp && tx_flit[r+1].head);
      end
    end
  end
endmodule
