// Isolated XiangShan Kunminghu V3 (DefaultConfig) CPU-Only Top Module
// Connects XSTop directly to soc_axi_ram (256-bit AXI4, 20-cycle, MAX_OUT=64)
// and soc_periph_hub (64->256-bit upsized) with zero Vortex GPU and zero NoC.
module cpu_only_top
  import soc_arch_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
  output logic        sim_exit_req,
  output logic [31:0] sim_exit_code,
  output logic [63:0] soc_cycle_cnt,
  output logic [63:0] mem_read_reqs,
  output logic [63:0] mem_write_reqs
);

  // ---------------- Slow Clocks (RTC div-100 & JTAG TCK div-8) ----------------
  logic [6:0] rtc_cnt_r;
  logic       rtc_clk_r;
  logic [2:0] jtag_cnt_r;
  logic       jtag_tck_r;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rtc_cnt_r  <= 7'd0;
      rtc_clk_r  <= 1'b0;
      jtag_cnt_r <= 3'd0;
      jtag_tck_r <= 1'b0;
    end else begin
      if (rtc_cnt_r == 7'd49) begin
        rtc_cnt_r <= 7'd0;
        rtc_clk_r <= ~rtc_clk_r;
      end else begin
        rtc_cnt_r <= rtc_cnt_r + 7'd1;
      end
      jtag_cnt_r <= jtag_cnt_r + 3'd1;
      if (jtag_cnt_r == 3'd3) begin
        jtag_tck_r <= ~jtag_tck_r;
      end
    end
  end

  // ---------------- XSTop Wires ----------------
  logic         xs_debug_reset;

  logic         mem_awready, mem_awvalid;
  logic [13:0]  mem_awid;
  logic [47:0]  mem_awaddr;
  logic [7:0]   mem_awlen;
  logic [2:0]   mem_awsize;
  logic [1:0]   mem_awburst;
  logic         mem_awlock;
  logic [3:0]   mem_awcache;
  logic [2:0]   mem_awprot;
  logic [3:0]   mem_awqos;
  logic         mem_wready, mem_wvalid;
  logic [255:0] mem_wdata;
  logic [31:0]  mem_wstrb;
  logic         mem_wlast;
  logic         mem_bready, mem_bvalid;
  logic [13:0]  mem_bid;
  logic [1:0]   mem_bresp;
  logic         mem_arready, mem_arvalid;
  logic [13:0]  mem_arid;
  logic [47:0]  mem_araddr;
  logic [7:0]   mem_arlen;
  logic [2:0]   mem_arsize;
  logic [1:0]   mem_arburst;
  logic         mem_arlock;
  logic [3:0]   mem_arcache;
  logic [2:0]   mem_arprot;
  logic [3:0]   mem_arqos;
  logic         mem_rready, mem_rvalid;
  logic [13:0]  mem_rid;
  logic [255:0] mem_rdata;
  logic [1:0]   mem_rresp;
  logic         mem_rlast;

  logic         periph_awready, periph_awvalid;
  logic [1:0]   periph_awid;
  logic [30:0]  periph_awaddr;
  logic [7:0]   periph_awlen;
  logic [2:0]   periph_awsize;
  logic [1:0]   periph_awburst;
  logic         periph_awlock;
  logic [3:0]   periph_awcache;
  logic [2:0]   periph_awprot;
  logic [3:0]   periph_awqos;
  logic         periph_wready, periph_wvalid;
  logic [63:0]  periph_wdata;
  logic [7:0]   periph_wstrb;
  logic         periph_wlast;
  logic         periph_bready, periph_bvalid;
  logic [1:0]   periph_bid;
  logic [1:0]   periph_bresp;
  logic         periph_arready, periph_arvalid;
  logic [1:0]   periph_arid;
  logic [30:0]  periph_araddr;
  logic [7:0]   periph_arlen;
  logic [2:0]   periph_arsize;
  logic [1:0]   periph_arburst;
  logic         periph_arlock;
  logic [3:0]   periph_arcache;
  logic [2:0]   periph_arprot;
  logic [3:0]   periph_arqos;
  logic         periph_rready, periph_rvalid;
  logic [1:0]   periph_rid;
  logic [63:0]  periph_rdata;
  logic [1:0]   periph_rresp;
  logic         periph_rlast;

  XSTop u_xstop (
    .nmi_0_0                                   (1'b0),
    .nmi_0_1                                   (1'b0),

    .peripheral_awready                        (periph_awready),
    .peripheral_awvalid                        (periph_awvalid),
    .peripheral_awid                           (periph_awid),
    .peripheral_awaddr                         (periph_awaddr),
    .peripheral_awlen                          (periph_awlen),
    .peripheral_awsize                         (periph_awsize),
    .peripheral_awburst                        (periph_awburst),
    .peripheral_awlock                         (periph_awlock),
    .peripheral_awcache                        (periph_awcache),
    .peripheral_awprot                         (periph_awprot),
    .peripheral_awqos                          (periph_awqos),
    .peripheral_wready                         (periph_wready),
    .peripheral_wvalid                         (periph_wvalid),
    .peripheral_wdata                          (periph_wdata),
    .peripheral_wstrb                          (periph_wstrb),
    .peripheral_wlast                          (periph_wlast),
    .peripheral_bready                         (periph_bready),
    .peripheral_bvalid                         (periph_bvalid),
    .peripheral_bid                            (periph_bid),
    .peripheral_bresp                          (periph_bresp),
    .peripheral_arready                        (periph_arready),
    .peripheral_arvalid                        (periph_arvalid),
    .peripheral_arid                           (periph_arid),
    .peripheral_araddr                         (periph_araddr),
    .peripheral_arlen                          (periph_arlen),
    .peripheral_arsize                         (periph_arsize),
    .peripheral_arburst                        (periph_arburst),
    .peripheral_arlock                         (periph_arlock),
    .peripheral_arcache                        (periph_arcache),
    .peripheral_arprot                         (periph_arprot),
    .peripheral_arqos                          (periph_arqos),
    .peripheral_rready                         (periph_rready),
    .peripheral_rvalid                         (periph_rvalid),
    .peripheral_rid                            (periph_rid),
    .peripheral_rdata                          (periph_rdata),
    .peripheral_rresp                          (periph_rresp),
    .peripheral_rlast                          (periph_rlast),

    .memory_awready                            (mem_awready),
    .memory_awvalid                            (mem_awvalid),
    .memory_awid                               (mem_awid),
    .memory_awaddr                             (mem_awaddr),
    .memory_awlen                              (mem_awlen),
    .memory_awsize                             (mem_awsize),
    .memory_awburst                            (mem_awburst),
    .memory_awlock                             (mem_awlock),
    .memory_awcache                            (mem_awcache),
    .memory_awprot                             (mem_awprot),
    .memory_awqos                              (mem_awqos),
    .memory_wready                             (mem_wready),
    .memory_wvalid                             (mem_wvalid),
    .memory_wdata                              (mem_wdata),
    .memory_wstrb                              (mem_wstrb),
    .memory_wlast                              (mem_wlast),
    .memory_bready                             (mem_bready),
    .memory_bvalid                             (mem_bvalid),
    .memory_bid                                (mem_bid),
    .memory_bresp                              (mem_bresp),
    .memory_arready                            (mem_arready),
    .memory_arvalid                            (mem_arvalid),
    .memory_arid                               (mem_arid),
    .memory_araddr                             (mem_araddr),
    .memory_arlen                              (mem_arlen),
    .memory_arsize                             (mem_arsize),
    .memory_arburst                            (mem_arburst),
    .memory_arlock                             (mem_arlock),
    .memory_arcache                            (mem_arcache),
    .memory_arprot                             (mem_arprot),
    .memory_arqos                              (mem_arqos),
    .memory_rready                             (mem_rready),
    .memory_rvalid                             (mem_rvalid),
    .memory_rid                                (mem_rid),
    .memory_rdata                              (mem_rdata),
    .memory_rresp                              (mem_rresp),
    .memory_rlast                              (mem_rlast),

    .io_clock                                  (clk),
    .io_reset                                  ((!rst_n) || xs_debug_reset),
    .io_sram_config                            (16'd0),
    .io_extIntrs                               (64'd0),
    .io_pll0_lock                              (1'b1),
    .io_pll0_ctrl_0                            (),
    .io_pll0_ctrl_1                            (),
    .io_pll0_ctrl_2                            (),
    .io_pll0_ctrl_3                            (),
    .io_pll0_ctrl_4                            (),
    .io_pll0_ctrl_5                            (),

    .io_systemjtag_jtag_TCK                    (jtag_tck_r),
    .io_systemjtag_jtag_TMS                    (1'b1),
    .io_systemjtag_jtag_TDI                    (1'b1),
    .io_systemjtag_jtag_TDO_data               (),
    .io_systemjtag_jtag_TDO_driven             (),
    .io_systemjtag_reset                       (!rst_n),
    .io_systemjtag_mfr_id                      (11'd0),
    .io_systemjtag_part_number                 (16'd0),
    .io_systemjtag_version                     (4'd0),
    .io_debug_reset                            (xs_debug_reset),
    .io_rtc_clock                              (rtc_clk_r),

    .io_cacheable_check_req_0_valid            (1'b0),
    .io_cacheable_check_req_0_bits_addr        (48'd0),
    .io_cacheable_check_req_0_bits_size        (2'd0),
    .io_cacheable_check_req_0_bits_cmd         (3'd0),
    .io_cacheable_check_req_1_valid            (1'b0),
    .io_cacheable_check_req_1_bits_addr        (48'd0),
    .io_cacheable_check_req_1_bits_size        (2'd0),
    .io_cacheable_check_req_1_bits_cmd         (3'd0),
    .io_cacheable_check_resp_0_ld              (),
    .io_cacheable_check_resp_0_st              (),
    .io_cacheable_check_resp_0_instr           (),
    .io_cacheable_check_resp_0_mmio            (),
    .io_cacheable_check_resp_0_atomic          (),
    .io_cacheable_check_resp_1_ld              (),
    .io_cacheable_check_resp_1_st              (),
    .io_cacheable_check_resp_1_instr           (),
    .io_cacheable_check_resp_1_mmio            (),
    .io_cacheable_check_resp_1_atomic          (),

    .io_riscv_wfi_0                            (),
    .io_riscv_critical_error_0                 (),
    .io_riscv_rst_vec_0                        (CPU_RST_VEC[47:0]),

    .io_traceCoreInterface_0_fromEncoder_enable(1'b0),
    .io_traceCoreInterface_0_fromEncoder_stall (1'b0),
    .io_traceCoreInterface_0_toEncoder_cause   (),
    .io_traceCoreInterface_0_toEncoder_tval    (),
    .io_traceCoreInterface_0_toEncoder_priv    (),
    .io_traceCoreInterface_0_toEncoder_mstatus (),
    .io_traceCoreInterface_0_toEncoder_valid   (),
    .io_traceCoreInterface_0_toEncoder_iaddr   (),
    .io_traceCoreInterface_0_toEncoder_itype   (),
    .io_traceCoreInterface_0_toEncoder_iretire (),
    .io_traceCoreInterface_0_toEncoder_ilastsize(),

    .imsic_axi4_awready                        (),
    .imsic_axi4_awvalid                        (1'b0),
    .imsic_axi4_awid                           (16'd0),
    .imsic_axi4_awaddr                         (32'd0),
    .imsic_axi4_awlen                          (8'd0),
    .imsic_axi4_awsize                         (3'd0),
    .imsic_axi4_awburst                        (2'd0),
    .imsic_axi4_awlock                         (1'b0),
    .imsic_axi4_awcache                        (4'd0),
    .imsic_axi4_awprot                         (3'd0),
    .imsic_axi4_awqos                          (4'd0),
    .imsic_axi4_wready                         (),
    .imsic_axi4_wvalid                         (1'b0),
    .imsic_axi4_wdata                          (32'd0),
    .imsic_axi4_wstrb                          (4'd0),
    .imsic_axi4_wlast                          (1'b0),
    .imsic_axi4_bready                         (1'b0),
    .imsic_axi4_bvalid                         (),
    .imsic_axi4_bid                            (),
    .imsic_axi4_bresp                          (),
    .imsic_axi4_arready                        (),
    .imsic_axi4_arvalid                        (1'b0),
    .imsic_axi4_arid                           (16'd0),
    .imsic_axi4_araddr                         (32'd0),
    .imsic_axi4_arlen                          (8'd0),
    .imsic_axi4_arsize                         (3'd0),
    .imsic_axi4_arburst                        (2'd0),
    .imsic_axi4_arlock                         (1'b0),
    .imsic_axi4_arcache                        (4'd0),
    .imsic_axi4_arprot                         (3'd0),
    .imsic_axi4_arqos                          (4'd0),
    .imsic_axi4_rready                         (1'b0),
    .imsic_axi4_rvalid                         (),
    .imsic_axi4_rid                            (),
    .imsic_axi4_rdata                          (),
    .imsic_axi4_rresp                          (),
    .imsic_axi4_rlast                          ()
  );

  // ---------------- Direct 256-bit AXI4 Shared DRAM (20 cycles, MAX_OUT=64) ----------------
  soc_axi_ram #(
    .AXI_ID_W   (14),
    .LATENCY_CYC(DRAM_LATENCY),
    .MAX_OUT    (64)
  ) u_ram (
    .clk                (clk),
    .rst_n              (rst_n),
    .s_axi_awvalid      (mem_awvalid),
    .s_axi_awready      (mem_awready),
    .s_axi_awaddr       ({16'd0, mem_awaddr}),
    .s_axi_awid         (mem_awid),
    .s_axi_awlen        (mem_awlen),
    .s_axi_awsize       (mem_awsize),
    .s_axi_awburst      (mem_awburst),
    .s_axi_wvalid       (mem_wvalid),
    .s_axi_wready       (mem_wready),
    .s_axi_wdata        (mem_wdata),
    .s_axi_wstrb        (mem_wstrb),
    .s_axi_wlast        (mem_wlast),
    .s_axi_bvalid       (mem_bvalid),
    .s_axi_bready       (mem_bready),
    .s_axi_bid          (mem_bid),
    .s_axi_bresp        (mem_bresp),
    .s_axi_arvalid      (mem_arvalid),
    .s_axi_arready      (mem_arready),
    .s_axi_araddr       ({16'd0, mem_araddr}),
    .s_axi_arid         (mem_arid),
    .s_axi_arlen        (mem_arlen),
    .s_axi_arsize       (mem_arsize),
    .s_axi_arburst      (mem_arburst),
    .s_axi_rvalid       (mem_rvalid),
    .s_axi_rready       (mem_rready),
    .s_axi_rdata        (mem_rdata),
    .s_axi_rlast        (mem_rlast),
    .s_axi_rid          (mem_rid),
    .s_axi_rresp        (mem_rresp),
    .stat_mem_read_reqs (mem_read_reqs),
    .stat_mem_write_reqs(mem_write_reqs)
  );

  // ---------------- Direct 64->256-bit Peripheral Hub ----------------
  logic [1:0]   p_aw_lane_r;
  logic         phub_awready, phub_wready;
  logic [255:0] phub_rdata;
  logic [63:0]  zero_stats [4];

  assign zero_stats[0] = 64'd0;
  assign zero_stats[1] = 64'd0;
  assign zero_stats[2] = 64'd0;
  assign zero_stats[3] = 64'd0;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      p_aw_lane_r <= 2'd0;
    end else if (periph_awvalid && phub_awready) begin
      p_aw_lane_r <= periph_awaddr[4:3];
    end
  end

  assign periph_awready = phub_awready;
  assign periph_wready  = phub_wready;
  assign periph_rdata   = phub_rdata[63:0];

  soc_periph_hub #(
    .AXI_ID_W(2)
  ) u_periph (
    .clk                (clk),
    .rst_n              (rst_n),
    .s_axi_awvalid      (periph_awvalid),
    .s_axi_awready      (phub_awready),
    .s_axi_awaddr       ({33'd0, periph_awaddr}),
    .s_axi_awid         (periph_awid),
    .s_axi_awlen        (periph_awlen),
    .s_axi_awsize       (periph_awsize),
    .s_axi_awburst      (periph_awburst),
    .s_axi_wvalid       (periph_wvalid),
    .s_axi_wready       (phub_wready),
    .s_axi_wdata        ({4{periph_wdata}}),
    .s_axi_wstrb        (32'({24'd0, periph_wstrb} << ({p_aw_lane_r, 3'b000}))),
    .s_axi_wlast        (periph_wlast),
    .s_axi_bvalid       (periph_bvalid),
    .s_axi_bready       (periph_bready),
    .s_axi_bid          (periph_bid),
    .s_axi_bresp        (periph_bresp),
    .s_axi_arvalid      (periph_arvalid),
    .s_axi_arready      (periph_arready),
    .s_axi_araddr       ({33'd0, periph_araddr}),
    .s_axi_arid         (periph_arid),
    .s_axi_arlen        (periph_arlen),
    .s_axi_arsize       (periph_arsize),
    .s_axi_arburst      (periph_arburst),
    .s_axi_rvalid       (periph_rvalid),
    .s_axi_rready       (periph_rready),
    .s_axi_rdata        (phub_rdata),
    .s_axi_rlast        (periph_rlast),
    .s_axi_rid          (periph_rid),
    .s_axi_rresp        (periph_rresp),
    .stat_vn_req_flits  (zero_stats),
    .stat_vn_rsp_flits  (zero_stats),
    .stat_stall_cycles  (zero_stats),
    .stat_pkt_injected  (zero_stats),
    .stat_mem_read_reqs (mem_read_reqs),
    .stat_mem_write_reqs(mem_write_reqs),
    .soc_cycle_cnt      (soc_cycle_cnt),
    .sim_exit_req       (sim_exit_req),
    .sim_exit_code      (sim_exit_code)
  );

endmodule
