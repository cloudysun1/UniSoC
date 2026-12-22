// XiangShan Host Complex Wrapper (Node 0,0):
//   - Wraps OpenXiangShan MinimalConfig XSTop (RELEASE=1, L3=256kB)
//   - Upsizes XSTop 64-bit peripheral AXI4 port to 256-bit
//   - Non-interleaving 2-to-1 AXI4 merger: {memory (256b), peripheral (64b->256b)} -> NoC Node (0,0)
module soc_xs_complex
  import soc_arch_pkg::*;
#(
  parameter int unsigned MST_ID_W = 16
) (
  input  logic clk,
  input  logic rst_n,
  input  logic vx_irq_done,

  // 256-bit AXI4 Master -> NoC Node (0,0) Initiator NI
  output logic                m_axi_awvalid,
  input  logic                m_axi_awready,
  output logic [63:0]         m_axi_awaddr,
  output logic [MST_ID_W-1:0] m_axi_awid,
  output logic [7:0]          m_axi_awlen,
  output logic [2:0]          m_axi_awsize,
  output logic [1:0]          m_axi_awburst,

  output logic                m_axi_wvalid,
  input  logic                m_axi_wready,
  output logic [255:0]        m_axi_wdata,
  output logic [31:0]         m_axi_wstrb,
  output logic                m_axi_wlast,

  input  logic                m_axi_bvalid,
  output logic                m_axi_bready,
  input  logic [MST_ID_W-1:0] m_axi_bid,
  input  logic [1:0]          m_axi_bresp,

  output logic                m_axi_arvalid,
  input  logic                m_axi_arready,
  output logic [63:0]         m_axi_araddr,
  output logic [MST_ID_W-1:0] m_axi_arid,
  output logic [7:0]          m_axi_arlen,
  output logic [2:0]          m_axi_arsize,
  output logic [1:0]          m_axi_arburst,

  input  logic                m_axi_rvalid,
  output logic                m_axi_rready,
  input  logic [255:0]        m_axi_rdata,
  input  logic                m_axi_rlast,
  input  logic [MST_ID_W-1:0] m_axi_rid,
  input  logic [1:0]          m_axi_rresp,

  output logic                xs_wfi,
  output logic                xs_critical_error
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

  logic         mem_awready;
  logic         mem_awvalid;
  logic [13:0]  mem_awid;
  logic [47:0]  mem_awaddr;
  logic [7:0]   mem_awlen;
  logic [2:0]   mem_awsize;
  logic [1:0]   mem_awburst;
  logic         mem_awlock;
  logic [3:0]   mem_awcache;
  logic [2:0]   mem_awprot;
  logic [3:0]   mem_awqos;
  logic         mem_wready;
  logic         mem_wvalid;
  logic [255:0] mem_wdata;
  logic [31:0]  mem_wstrb;
  logic         mem_wlast;
  logic         mem_bready;
  logic         mem_bvalid;
  logic [13:0]  mem_bid;
  logic [1:0]   mem_bresp;
  logic         mem_arready;
  logic         mem_arvalid;
  logic [13:0]  mem_arid;
  logic [47:0]  mem_araddr;
  logic [7:0]   mem_arlen;
  logic [2:0]   mem_arsize;
  logic [1:0]   mem_arburst;
  logic         mem_arlock;
  logic [3:0]   mem_arcache;
  logic [2:0]   mem_arprot;
  logic [3:0]   mem_arqos;
  logic         mem_rready;
  logic         mem_rvalid;
  logic [13:0]  mem_rid;
  logic [255:0] mem_rdata;
  logic [1:0]   mem_rresp;
  logic         mem_rlast;

  logic         periph_awready;
  logic         periph_awvalid;
  logic [1:0]   periph_awid;
  logic [30:0]  periph_awaddr;
  logic [7:0]   periph_awlen;
  logic [2:0]   periph_awsize;
  logic [1:0]   periph_awburst;
  logic         periph_awlock;
  logic [3:0]   periph_awcache;
  logic [2:0]   periph_awprot;
  logic [3:0]   periph_awqos;
  logic         periph_wready;
  logic         periph_wvalid;
  logic [63:0]  periph_wdata;
  logic [7:0]   periph_wstrb;
  logic         periph_wlast;
  logic         periph_bready;
  logic         periph_bvalid;
  logic [1:0]   periph_bid;
  logic [1:0]   periph_bresp;
  logic         periph_arready;
  logic         periph_arvalid;
  logic [1:0]   periph_arid;
  logic [30:0]  periph_araddr;
  logic [7:0]   periph_arlen;
  logic [2:0]   periph_arsize;
  logic [1:0]   periph_arburst;
  logic         periph_arlock;
  logic [3:0]   periph_arcache;
  logic [2:0]   periph_arprot;
  logic [3:0]   periph_arqos;
  logic         periph_rready;
  logic         periph_rvalid;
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
    .io_extIntrs                               ({63'd0, vx_irq_done}),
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

    .io_riscv_wfi_0                            (xs_wfi),
    .io_riscv_critical_error_0                 (xs_critical_error),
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

`ifdef SOC_MULTI_HART
    `include "soc_harts.svh"
`else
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
`endif
  );

  // ---------------- Peripheral 64 -> 256-bit Write Upsizer ----------------
  typedef enum logic [1:0] { PWR_IDLE, PWR_W, PWR_ISSUE } pwr_state_t;
  pwr_state_t  pwr_state;
  logic [63:0] pwr_addr_r;
  logic [1:0]  pwr_id_r;
  logic [7:0]  pwr_len_r;
  logic [2:0]  pwr_size_r;
  logic [1:0]  pwr_burst_r;
  logic [255:0] pwr_wdata_r;
  logic [31:0]  pwr_wstrb_r;

  assign periph_awready = (pwr_state == PWR_IDLE);
  assign periph_wready  = (pwr_state == PWR_W);

  // ---------------- Peripheral 64 -> 256-bit Single-Outstanding Read Upsizer ----------------
  logic       prd_active_r;
  logic [1:0] prd_lane_r;

  // ---------------- 2-to-1 Non-Interleaving AXI4 Write Merger ----------------
  // ID bit[15]: 0 = memory, 1 = peripheral
  typedef enum logic [1:0] { WMUX_IDLE, WMUX_MEM_W, WMUX_PERIPH_W } wmux_state_t;
  wmux_state_t wmux_state;
  logic        wmux_rr_r;

  wire p_aw_req_valid = (pwr_state == PWR_ISSUE);
  logic grant_mem_aw, grant_periph_aw;

  always_comb begin
    grant_mem_aw    = 1'b0;
    grant_periph_aw = 1'b0;
    if (wmux_state == WMUX_IDLE) begin
      if (mem_awvalid && p_aw_req_valid) begin
        if (wmux_rr_r) grant_periph_aw = 1'b1;
        else           grant_mem_aw    = 1'b1;
      end else if (mem_awvalid) begin
        grant_mem_aw = 1'b1;
      end else if (p_aw_req_valid) begin
        grant_periph_aw = 1'b1;
      end
    end
  end

  assign m_axi_awvalid = grant_mem_aw || grant_periph_aw;
  assign m_axi_awaddr  = grant_periph_aw ? pwr_addr_r  : {16'd0, mem_awaddr};
  assign m_axi_awid    = grant_periph_aw ? {1'b1, 13'd0, pwr_id_r} : {2'b00, mem_awid};
  assign m_axi_awlen   = grant_periph_aw ? pwr_len_r   : mem_awlen;
  assign m_axi_awsize  = grant_periph_aw ? pwr_size_r  : mem_awsize;
  assign m_axi_awburst = grant_periph_aw ? pwr_burst_r : mem_awburst;

  assign mem_awready   = grant_mem_aw && m_axi_awready;

  assign m_axi_wvalid  = (wmux_state == WMUX_MEM_W)    ? mem_wvalid  :
                         (wmux_state == WMUX_PERIPH_W) ? 1'b1        : 1'b0;
  assign m_axi_wdata   = (wmux_state == WMUX_PERIPH_W) ? pwr_wdata_r : mem_wdata;
  assign m_axi_wstrb   = (wmux_state == WMUX_PERIPH_W) ? pwr_wstrb_r : mem_wstrb;
  assign m_axi_wlast   = (wmux_state == WMUX_PERIPH_W) ? 1'b1        : mem_wlast;

  assign mem_wready    = (wmux_state == WMUX_MEM_W) && m_axi_wready;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      pwr_state   <= PWR_IDLE;
      pwr_addr_r  <= 64'd0;
      pwr_id_r    <= 2'd0;
      pwr_len_r   <= 8'd0;
      pwr_size_r  <= 3'd0;
      pwr_burst_r <= 2'd0;
      pwr_wdata_r <= 256'd0;
      pwr_wstrb_r <= 32'd0;
      wmux_state  <= WMUX_IDLE;
      wmux_rr_r   <= 1'b0;
    end else begin
      // Peripheral write upsizer FSM
      case (pwr_state)
        PWR_IDLE: begin
          if (periph_awvalid) begin
            pwr_addr_r  <= {33'd0, periph_awaddr};
            pwr_id_r    <= periph_awid;
            pwr_len_r   <= periph_awlen;
            pwr_size_r  <= periph_awsize;
            pwr_burst_r <= periph_awburst;
            pwr_state   <= PWR_W;
          end
        end
        PWR_W: begin
          if (periph_wvalid) begin
            pwr_wdata_r <= 256'd0;
            pwr_wstrb_r <= 32'd0;
            pwr_wdata_r[(pwr_addr_r[4:3] * 64) +: 64] <= periph_wdata;
            pwr_wstrb_r[(pwr_addr_r[4:3] * 8)  +: 8]  <= periph_wstrb;
            pwr_state   <= PWR_ISSUE;
          end
        end
        PWR_ISSUE: begin
          if ((wmux_state == WMUX_PERIPH_W) && m_axi_wready) begin
            pwr_state <= PWR_IDLE;
          end
        end
        default: pwr_state <= PWR_IDLE;
      endcase

      // Shared Write AW+W channel lock
      case (wmux_state)
        WMUX_IDLE: begin
          if (grant_mem_aw && m_axi_awready) begin
            wmux_state <= WMUX_MEM_W;
            wmux_rr_r  <= 1'b1;
          end else if (grant_periph_aw && m_axi_awready) begin
            wmux_state <= WMUX_PERIPH_W;
            wmux_rr_r  <= 1'b0;
          end
        end
        WMUX_MEM_W: begin
          if (mem_wvalid && m_axi_wready && mem_wlast) begin
            wmux_state <= WMUX_IDLE;
          end
        end
        WMUX_PERIPH_W: begin
          if (m_axi_wready) begin
            wmux_state <= WMUX_IDLE;
          end
        end
        default: wmux_state <= WMUX_IDLE;
      endcase
    end
  end

  // ---------------- 2-to-1 AXI4 Read AR Merger ----------------
  logic rmux_rr_r;
  wire  p_ar_eligible = periph_arvalid && !prd_active_r;
  logic grant_mem_ar, grant_periph_ar;

  always_comb begin
    grant_mem_ar    = 1'b0;
    grant_periph_ar = 1'b0;
    if (mem_arvalid && p_ar_eligible) begin
      if (rmux_rr_r) grant_periph_ar = 1'b1;
      else           grant_mem_ar    = 1'b1;
    end else if (mem_arvalid) begin
      grant_mem_ar = 1'b1;
    end else if (p_ar_eligible) begin
      grant_periph_ar = 1'b1;
    end
  end

  assign m_axi_arvalid  = grant_mem_ar || grant_periph_ar;
  assign m_axi_araddr   = grant_periph_ar ? {33'd0, periph_araddr} : {16'd0, mem_araddr};
  assign m_axi_arid     = grant_periph_ar ? {1'b1, 13'd0, periph_arid} : {2'b00, mem_arid};
  assign m_axi_arlen    = grant_periph_ar ? periph_arlen   : mem_arlen;
  assign m_axi_arsize   = grant_periph_ar ? periph_arsize  : mem_arsize;
  assign m_axi_arburst  = grant_periph_ar ? periph_arburst : mem_arburst;

  assign mem_arready    = grant_mem_ar    && m_axi_arready;
  assign periph_arready = grant_periph_ar && m_axi_arready;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      prd_active_r <= 1'b0;
      prd_lane_r   <= 2'd0;
      rmux_rr_r    <= 1'b0;
    end else begin
      if (grant_mem_ar && m_axi_arready) begin
        rmux_rr_r <= 1'b1;
      end else if (grant_periph_ar && m_axi_arready) begin
        prd_active_r <= 1'b1;
        prd_lane_r   <= periph_araddr[4:3];
        rmux_rr_r    <= 1'b0;
      end

      if (periph_rvalid && periph_rready && periph_rlast) begin
        prd_active_r <= 1'b0;
      end
    end
  end

  // ---------------- B and R Response Demux ----------------
  assign mem_bvalid    = m_axi_bvalid && !m_axi_bid[MST_ID_W-1];
  assign mem_bid       = m_axi_bid[13:0];
  assign mem_bresp     = m_axi_bresp;

  assign periph_bvalid = m_axi_bvalid && m_axi_bid[MST_ID_W-1];
  assign periph_bid    = m_axi_bid[1:0];
  assign periph_bresp  = m_axi_bresp;

  assign m_axi_bready  = m_axi_bid[MST_ID_W-1] ? periph_bready : mem_bready;

  assign mem_rvalid    = m_axi_rvalid && !m_axi_rid[MST_ID_W-1];
  assign mem_rid       = m_axi_rid[13:0];
  assign mem_rdata     = m_axi_rdata;
  assign mem_rresp     = m_axi_rresp;
  assign mem_rlast     = m_axi_rlast;

  assign periph_rvalid = m_axi_rvalid && m_axi_rid[MST_ID_W-1];
  assign periph_rid    = m_axi_rid[1:0];
  assign periph_rdata  = m_axi_rdata[(prd_lane_r * 64) +: 64];
  assign periph_rresp  = m_axi_rresp;
  assign periph_rlast  = m_axi_rlast;

  assign m_axi_rready  = m_axi_rid[MST_ID_W-1] ? periph_rready : memory_rready_unused(periph_rready, mem_rready);

  function automatic logic memory_rready_unused(input logic pr, input logic mr);
    return mr;
  endfunction

endmodule
