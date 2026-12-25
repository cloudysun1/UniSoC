// Complete Top-Level Heterogeneous SoC RTL:
//   Node (0,0): OpenXiangShan Kunminghu V3 DefaultConfig Host Complex (soc_xs_complex)
//   Node (1,0): Vortex v3.0 RV64 GPGPU Complex (soc_vortex_complex)
//   Node (0,1): SoC Peripheral & NoC Telemetry Hub (soc_periph_hub)
//   Node (1,1): Shared LiteDRAM DDR4 controller
//   Interconnect: 2x2 Dual-VN XY-Routed Wormhole Mesh NoC (soc_constellation)
module soc_top
  import soc_arch_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
`ifdef SYNTHESIS
  `include "soc_dfi_ports.svh"
  output logic        uart_tx_valid,
  output logic [7:0]  uart_tx_data,
  input  logic        uart_tx_ready,
`endif
  output logic        sim_exit_valid,
  output logic [31:0] sim_exit_code,
  output logic [63:0] soc_cycles,
  output logic [63:0] stat_mem_read_reqs,
  output logic [63:0] stat_mem_write_reqs
);
  localparam int unsigned MST_ID_W = 16;
  localparam int unsigned SLV_ID_W = 20;

  // XiangShan Master -> NoC (0,0)
  logic                xs_awvalid, xs_awready, xs_wvalid, xs_wready, xs_wlast;
  logic [63:0]         xs_awaddr, xs_araddr;
  logic [MST_ID_W-1:0] xs_awid, xs_bid, xs_arid, xs_rid;
  logic [7:0]          xs_awlen, xs_arlen;
  logic [2:0]          xs_awsize, xs_arsize;
  logic [1:0]          xs_awburst, xs_arburst, xs_bresp, xs_rresp;
  logic [255:0]        xs_wdata, xs_rdata;
  logic [31:0]         xs_wstrb;
  logic                xs_bvalid, xs_bready, xs_arvalid, xs_arready, xs_rvalid, xs_rready, xs_rlast;
  logic                xs_wfi, xs_critical_error;

  // Vortex Master -> NoC (1,0)
  logic                vx_m_awvalid, vx_m_awready, vx_m_wvalid, vx_m_wready, vx_m_wlast;
  logic [63:0]         vx_m_awaddr, vx_m_araddr;
  logic [MST_ID_W-1:0] vx_m_awid, vx_m_bid, vx_m_arid, vx_m_rid;
  logic [7:0]          vx_m_awlen, vx_m_arlen;
  logic [2:0]          vx_m_awsize, vx_m_arsize;
  logic [1:0]          vx_m_awburst, vx_m_arburst, vx_m_bresp, vx_m_rresp;
  logic [255:0]        vx_m_wdata, vx_m_rdata;
  logic [31:0]         vx_m_wstrb;
  logic                vx_m_bvalid, vx_m_bready, vx_m_arvalid, vx_m_arready, vx_m_rvalid, vx_m_rready, vx_m_rlast;

  // NoC (1,0) -> Vortex MMIO Slave
  logic                vx_s_awvalid, vx_s_awready, vx_s_wvalid, vx_s_wready, vx_s_wlast;
  logic [63:0]         vx_s_awaddr, vx_s_araddr;
  logic [SLV_ID_W-1:0] vx_s_awid, vx_s_bid, vx_s_arid, vx_s_rid;
  logic [7:0]          vx_s_awlen, vx_s_arlen;
  logic [2:0]          vx_s_awsize, vx_s_arsize;
  logic [1:0]          vx_s_awburst, vx_s_arburst, vx_s_bresp, vx_s_rresp;
  logic [255:0]        vx_s_wdata, vx_s_rdata;
  logic [31:0]         vx_s_wstrb;
  logic                vx_s_bvalid, vx_s_bready, vx_s_arvalid, vx_s_arready, vx_s_rvalid, vx_s_rready, vx_s_rlast;
  logic                vx_irq_done;

  // NoC (0,1) -> Periph Hub
  logic                periph_awvalid, periph_awready, periph_wvalid, periph_wready, periph_wlast;
  logic [63:0]         periph_awaddr, periph_araddr;
  logic [SLV_ID_W-1:0] periph_awid, periph_bid, periph_arid, periph_rid;
  logic [7:0]          periph_awlen, periph_arlen;
  logic [2:0]          periph_awsize, periph_arsize;
  logic [1:0]          periph_awburst, periph_arburst, periph_bresp, periph_rresp;
  logic [255:0]        periph_wdata, periph_rdata;
  logic [31:0]         periph_wstrb;
  logic                periph_bvalid, periph_bready, periph_arvalid, periph_arready, periph_rvalid, periph_rready, periph_rlast;

  // NoC (1,1) -> Shared DRAM
  logic                dram_awvalid, dram_awready, dram_wvalid, dram_wready, dram_wlast;
  logic [63:0]         dram_awaddr, dram_araddr;
  logic [SLV_ID_W-1:0] dram_awid, dram_bid, dram_arid, dram_rid;
  logic [7:0]          dram_awlen, dram_arlen;
  logic [2:0]          dram_awsize, dram_arsize;
  logic [1:0]          dram_awburst, dram_arburst, dram_bresp, dram_rresp;
  logic [255:0]        dram_wdata, dram_rdata;
  logic [31:0]         dram_wstrb;
  logic                dram_bvalid, dram_bready, dram_arvalid, dram_arready, dram_rvalid, dram_rready, dram_rlast;

  // Telemetry wires
  logic [63:0] stat_vn_req_flits [4];
  logic [63:0] stat_vn_rsp_flits [4];
  logic [63:0] stat_stall_cycles [4];
  logic [63:0] stat_pkt_injected [4];

  soc_xs_complex #(
    .MST_ID_W(MST_ID_W)
  ) u_xs_complex (
    .clk              (clk),
    .rst_n            (rst_n),
    .vx_irq_done      (vx_irq_done),
    .m_axi_awvalid    (xs_awvalid),
    .m_axi_awready    (xs_awready),
    .m_axi_awaddr     (xs_awaddr),
    .m_axi_awid       (xs_awid),
    .m_axi_awlen      (xs_awlen),
    .m_axi_awsize     (xs_awsize),
    .m_axi_awburst    (xs_awburst),
    .m_axi_wvalid     (xs_wvalid),
    .m_axi_wready     (xs_wready),
    .m_axi_wdata      (xs_wdata),
    .m_axi_wstrb      (xs_wstrb),
    .m_axi_wlast      (xs_wlast),
    .m_axi_bvalid     (xs_bvalid),
    .m_axi_bready     (xs_bready),
    .m_axi_bid        (xs_bid),
    .m_axi_bresp      (xs_bresp),
    .m_axi_arvalid    (xs_arvalid),
    .m_axi_arready    (xs_arready),
    .m_axi_araddr     (xs_araddr),
    .m_axi_arid       (xs_arid),
    .m_axi_arlen      (xs_arlen),
    .m_axi_arsize     (xs_arsize),
    .m_axi_arburst    (xs_arburst),
    .m_axi_rvalid     (xs_rvalid),
    .m_axi_rready     (xs_rready),
    .m_axi_rdata      (xs_rdata),
    .m_axi_rlast      (xs_rlast),
    .m_axi_rid        (xs_rid),
    .m_axi_rresp      (xs_rresp),
    .xs_wfi           (xs_wfi),
    .xs_critical_error(xs_critical_error)
  );

  soc_vortex_complex #(
    .MST_ID_W(MST_ID_W),
    .SLV_ID_W(SLV_ID_W)
  ) u_vortex_complex (
    .clk          (clk),
    .rst_n        (rst_n),
    .m_axi_awvalid(vx_m_awvalid),
    .m_axi_awready(vx_m_awready),
    .m_axi_awaddr (vx_m_awaddr),
    .m_axi_awid   (vx_m_awid),
    .m_axi_awlen  (vx_m_awlen),
    .m_axi_awsize (vx_m_awsize),
    .m_axi_awburst(vx_m_awburst),
    .m_axi_wvalid (vx_m_wvalid),
    .m_axi_wready (vx_m_wready),
    .m_axi_wdata  (vx_m_wdata),
    .m_axi_wstrb  (vx_m_wstrb),
    .m_axi_wlast  (vx_m_wlast),
    .m_axi_bvalid (vx_m_bvalid),
    .m_axi_bready (vx_m_bready),
    .m_axi_bid    (vx_m_bid),
    .m_axi_bresp  (vx_m_bresp),
    .m_axi_arvalid(vx_m_arvalid),
    .m_axi_arready(vx_m_arready),
    .m_axi_araddr (vx_m_araddr),
    .m_axi_arid   (vx_m_arid),
    .m_axi_arlen  (vx_m_arlen),
    .m_axi_arsize (vx_m_arsize),
    .m_axi_arburst(vx_m_arburst),
    .m_axi_rvalid (vx_m_rvalid),
    .m_axi_rready (vx_m_rready),
    .m_axi_rdata  (vx_m_rdata),
    .m_axi_rlast  (vx_m_rlast),
    .m_axi_rid    (vx_m_rid),
    .m_axi_rresp  (vx_m_rresp),
    .s_axi_awvalid(vx_s_awvalid),
    .s_axi_awready(vx_s_awready),
    .s_axi_awaddr (vx_s_awaddr),
    .s_axi_awid   (vx_s_awid),
    .s_axi_awlen  (vx_s_awlen),
    .s_axi_awsize (vx_s_awsize),
    .s_axi_awburst(vx_s_awburst),
    .s_axi_wvalid (vx_s_wvalid),
    .s_axi_wready (vx_s_wready),
    .s_axi_wdata  (vx_s_wdata),
    .s_axi_wstrb  (vx_s_wstrb),
    .s_axi_wlast  (vx_s_wlast),
    .s_axi_bvalid (vx_s_bvalid),
    .s_axi_bready (vx_s_bready),
    .s_axi_bid    (vx_s_bid),
    .s_axi_bresp  (vx_s_bresp),
    .s_axi_arvalid(vx_s_arvalid),
    .s_axi_arready(vx_s_arready),
    .s_axi_araddr (vx_s_araddr),
    .s_axi_arid   (vx_s_arid),
    .s_axi_arlen  (vx_s_arlen),
    .s_axi_arsize (vx_s_arsize),
    .s_axi_arburst(vx_s_arburst),
    .s_axi_rvalid (vx_s_rvalid),
    .s_axi_rready (vx_s_rready),
    .s_axi_rdata  (vx_s_rdata),
    .s_axi_rlast  (vx_s_rlast),
    .s_axi_rid    (vx_s_rid),
    .s_axi_rresp  (vx_s_rresp),
    .irq_done     (vx_irq_done)
  );

  soc_constellation #(
    .MST_ID_W(MST_ID_W),
    .SLV_ID_W(SLV_ID_W)
  ) u_constellation (
    .clk              (clk),
    .rst_n            (rst_n),
    .xs_awvalid       (xs_awvalid),
    .xs_awready       (xs_awready),
    .xs_awaddr        (xs_awaddr),
    .xs_awid          (xs_awid),
    .xs_awlen         (xs_awlen),
    .xs_awsize        (xs_awsize),
    .xs_awburst       (xs_awburst),
    .xs_wvalid        (xs_wvalid),
    .xs_wready        (xs_wready),
    .xs_wdata         (xs_wdata),
    .xs_wstrb         (xs_wstrb),
    .xs_wlast         (xs_wlast),
    .xs_bvalid        (xs_bvalid),
    .xs_bready        (xs_bready),
    .xs_bid           (xs_bid),
    .xs_bresp         (xs_bresp),
    .xs_arvalid       (xs_arvalid),
    .xs_arready       (xs_arready),
    .xs_araddr        (xs_araddr),
    .xs_arid          (xs_arid),
    .xs_arlen         (xs_arlen),
    .xs_arsize        (xs_arsize),
    .xs_arburst       (xs_arburst),
    .xs_rvalid        (xs_rvalid),
    .xs_rready        (xs_rready),
    .xs_rdata         (xs_rdata),
    .xs_rlast         (xs_rlast),
    .xs_rid           (xs_rid),
    .xs_rresp         (xs_rresp),
    .vx_m_awvalid     (vx_m_awvalid),
    .vx_m_awready     (vx_m_awready),
    .vx_m_awaddr      (vx_m_awaddr),
    .vx_m_awid        (vx_m_awid),
    .vx_m_awlen       (vx_m_awlen),
    .vx_m_awsize      (vx_m_awsize),
    .vx_m_awburst     (vx_m_awburst),
    .vx_m_wvalid      (vx_m_wvalid),
    .vx_m_wready      (vx_m_wready),
    .vx_m_wdata       (vx_m_wdata),
    .vx_m_wstrb       (vx_m_wstrb),
    .vx_m_wlast       (vx_m_wlast),
    .vx_m_bvalid      (vx_m_bvalid),
    .vx_m_bready      (vx_m_bready),
    .vx_m_bid         (vx_m_bid),
    .vx_m_bresp       (vx_m_bresp),
    .vx_m_arvalid     (vx_m_arvalid),
    .vx_m_arready     (vx_m_arready),
    .vx_m_araddr      (vx_m_araddr),
    .vx_m_arid        (vx_m_arid),
    .vx_m_arlen       (vx_m_arlen),
    .vx_m_arsize      (vx_m_arsize),
    .vx_m_arburst     (vx_m_arburst),
    .vx_m_rvalid      (vx_m_rvalid),
    .vx_m_rready      (vx_m_rready),
    .vx_m_rdata       (vx_m_rdata),
    .vx_m_rlast       (vx_m_rlast),
    .vx_m_rid         (vx_m_rid),
    .vx_m_rresp       (vx_m_rresp),
    .vx_s_awvalid     (vx_s_awvalid),
    .vx_s_awready     (vx_s_awready),
    .vx_s_awaddr      (vx_s_awaddr),
    .vx_s_awid        (vx_s_awid),
    .vx_s_awlen       (vx_s_awlen),
    .vx_s_awsize      (vx_s_awsize),
    .vx_s_awburst     (vx_s_awburst),
    .vx_s_wvalid      (vx_s_wvalid),
    .vx_s_wready      (vx_s_wready),
    .vx_s_wdata       (vx_s_wdata),
    .vx_s_wstrb       (vx_s_wstrb),
    .vx_s_wlast       (vx_s_wlast),
    .vx_s_bvalid      (vx_s_bvalid),
    .vx_s_bready      (vx_s_bready),
    .vx_s_bid         (vx_s_bid),
    .vx_s_bresp       (vx_s_bresp),
    .vx_s_arvalid     (vx_s_arvalid),
    .vx_s_arready     (vx_s_arready),
    .vx_s_araddr      (vx_s_araddr),
    .vx_s_arid        (vx_s_arid),
    .vx_s_arlen       (vx_s_arlen),
    .vx_s_arsize      (vx_s_arsize),
    .vx_s_arburst     (vx_s_arburst),
    .vx_s_rvalid      (vx_s_rvalid),
    .vx_s_rready      (vx_s_rready),
    .vx_s_rdata       (vx_s_rdata),
    .vx_s_rlast       (vx_s_rlast),
    .vx_s_rid         (vx_s_rid),
    .vx_s_rresp       (vx_s_rresp),
    .periph_awvalid   (periph_awvalid),
    .periph_awready   (periph_awready),
    .periph_awaddr    (periph_awaddr),
    .periph_awid      (periph_awid),
    .periph_awlen     (periph_awlen),
    .periph_awsize    (periph_awsize),
    .periph_awburst   (periph_awburst),
    .periph_wvalid    (periph_wvalid),
    .periph_wready    (periph_wready),
    .periph_wdata     (periph_wdata),
    .periph_wstrb     (periph_wstrb),
    .periph_wlast     (periph_wlast),
    .periph_bvalid    (periph_bvalid),
    .periph_bready    (periph_bready),
    .periph_bid       (periph_bid),
    .periph_bresp     (periph_bresp),
    .periph_arvalid   (periph_arvalid),
    .periph_arready   (periph_arready),
    .periph_araddr    (periph_araddr),
    .periph_arid      (periph_arid),
    .periph_arlen     (periph_arlen),
    .periph_arsize    (periph_arsize),
    .periph_arburst   (periph_arburst),
    .periph_rvalid    (periph_rvalid),
    .periph_rready    (periph_rready),
    .periph_rdata     (periph_rdata),
    .periph_rlast     (periph_rlast),
    .periph_rid       (periph_rid),
    .periph_rresp     (periph_rresp),
    .dram_awvalid     (dram_awvalid),
    .dram_awready     (dram_awready),
    .dram_awaddr      (dram_awaddr),
    .dram_awid        (dram_awid),
    .dram_awlen       (dram_awlen),
    .dram_awsize      (dram_awsize),
    .dram_awburst     (dram_awburst),
    .dram_wvalid      (dram_wvalid),
    .dram_wready      (dram_wready),
    .dram_wdata       (dram_wdata),
    .dram_wstrb       (dram_wstrb),
    .dram_wlast       (dram_wlast),
    .dram_bvalid      (dram_bvalid),
    .dram_bready      (dram_bready),
    .dram_bid         (dram_bid),
    .dram_bresp       (dram_bresp),
    .dram_arvalid     (dram_arvalid),
    .dram_arready     (dram_arready),
    .dram_araddr      (dram_araddr),
    .dram_arid        (dram_arid),
    .dram_arlen       (dram_arlen),
    .dram_arsize      (dram_arsize),
    .dram_arburst     (dram_arburst),
    .dram_rvalid      (dram_rvalid),
    .dram_rready      (dram_rready),
    .dram_rdata       (dram_rdata),
    .dram_rlast       (dram_rlast),
    .dram_rid         (dram_rid),
    .dram_rresp       (dram_rresp),
    .stat_vn_req_flits(stat_vn_req_flits),
    .stat_vn_rsp_flits(stat_vn_rsp_flits),
    .stat_stall_cycles(stat_stall_cycles),
    .stat_pkt_injected(stat_pkt_injected)
  );

  soc_periph_hub #(
    .AXI_ID_W(SLV_ID_W)
  ) u_periph_hub (
`ifdef SYNTHESIS
    .uart_tx_valid, .uart_tx_data, .uart_tx_ready,
`endif
    .clk                (clk),
    .rst_n              (rst_n),
    .s_axi_awvalid      (periph_awvalid),
    .s_axi_awready      (periph_awready),
    .s_axi_awaddr       (periph_awaddr),
    .s_axi_awid         (periph_awid),
    .s_axi_awlen        (periph_awlen),
    .s_axi_awsize       (periph_awsize),
    .s_axi_awburst      (periph_awburst),
    .s_axi_wvalid       (periph_wvalid),
    .s_axi_wready       (periph_wready),
    .s_axi_wdata        (periph_wdata),
    .s_axi_wstrb        (periph_wstrb),
    .s_axi_wlast        (periph_wlast),
    .s_axi_bvalid       (periph_bvalid),
    .s_axi_bready       (periph_bready),
    .s_axi_bid          (periph_bid),
    .s_axi_bresp        (periph_bresp),
    .s_axi_arvalid      (periph_arvalid),
    .s_axi_arready      (periph_arready),
    .s_axi_araddr       (periph_araddr),
    .s_axi_arid         (periph_arid),
    .s_axi_arlen        (periph_arlen),
    .s_axi_arsize       (periph_arsize),
    .s_axi_arburst      (periph_arburst),
    .s_axi_rvalid       (periph_rvalid),
    .s_axi_rready       (periph_rready),
    .s_axi_rdata        (periph_rdata),
    .s_axi_rlast        (periph_rlast),
    .s_axi_rid          (periph_rid),
    .s_axi_rresp        (periph_rresp),
    .stat_vn_req_flits  (stat_vn_req_flits),
    .stat_vn_rsp_flits  (stat_vn_rsp_flits),
    .stat_stall_cycles  (stat_stall_cycles),
    .stat_pkt_injected  (stat_pkt_injected),
    .stat_mem_read_reqs (stat_mem_read_reqs),
    .stat_mem_write_reqs(stat_mem_write_reqs),
    .soc_cycle_cnt      (soc_cycles),
    .sim_exit_req       (sim_exit_valid),
    .sim_exit_code      (sim_exit_code)
  );

`ifdef SYNTHESIS
  soc_ddr4_hw #(.AXI_ID_W(SLV_ID_W)) u_ddr4 (
    .dfi_ce, .dfi_address, .dfi_bank, .dfi_cas_n, .dfi_ras_n, .dfi_we_n,
    .dfi_cs_n, .dfi_cke, .dfi_odt, .dfi_reset_n, .dfi_wrdata,
    .dfi_wrdata_en, .dfi_wrdata_mask, .dfi_rddata_en, .dfi_rddata,
`elsif SOC_LEGACY_RAM
  soc_axi_ram #(
    .AXI_ID_W   (SLV_ID_W),
    .LATENCY_CYC(DRAM_LATENCY),
    .MAX_OUT    (64)
  ) u_axi_ram (
`else
  soc_ddr4_sim #(.AXI_ID_W(SLV_ID_W)) u_ddr4 (
`endif
    .clk                (clk),
    .rst_n              (rst_n),
    .s_axi_awvalid      (dram_awvalid),
    .s_axi_awready      (dram_awready),
    .s_axi_awaddr       (dram_awaddr),
    .s_axi_awid         (dram_awid),
    .s_axi_awlen        (dram_awlen),
    .s_axi_awsize       (dram_awsize),
    .s_axi_awburst      (dram_awburst),
    .s_axi_wvalid       (dram_wvalid),
    .s_axi_wready       (dram_wready),
    .s_axi_wdata        (dram_wdata),
    .s_axi_wstrb        (dram_wstrb),
    .s_axi_wlast        (dram_wlast),
    .s_axi_bvalid       (dram_bvalid),
    .s_axi_bready       (dram_bready),
    .s_axi_bid          (dram_bid),
    .s_axi_bresp        (dram_bresp),
    .s_axi_arvalid      (dram_arvalid),
    .s_axi_arready      (dram_arready),
    .s_axi_araddr       (dram_araddr),
    .s_axi_arid         (dram_arid),
    .s_axi_arlen        (dram_arlen),
    .s_axi_arsize       (dram_arsize),
    .s_axi_arburst      (dram_arburst),
    .s_axi_rvalid       (dram_rvalid),
    .s_axi_rready       (dram_rready),
    .s_axi_rdata        (dram_rdata),
    .s_axi_rlast        (dram_rlast),
    .s_axi_rid          (dram_rid),
    .s_axi_rresp        (dram_rresp),
    .stat_mem_read_reqs (stat_mem_read_reqs),
    .stat_mem_write_reqs(stat_mem_write_reqs)
  );

endmodule
