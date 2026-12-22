// Vortex GPGPU Complex Wrapper (Node 1,0):
//   - Wraps Vortex_axi (XLEN=64, 256-bit AXI4 Master -> NoC Node 1,0)
//   - Exposes 256-bit AXI4 Slave MMIO Control & DCR Window (0x5001_0000 .. 0x5001_FFFF)
`include "VX_define.vh"

module soc_vortex_complex
  import soc_arch_pkg::*;
  import VX_gpu_pkg::*;
#(
  parameter int unsigned MST_ID_W = 16,
  parameter int unsigned SLV_ID_W = 20
) (
  input  logic clk,
  input  logic rst_n,

  // ---------------- AXI4 Master (to NoC Node 1,0 Initiator NI) ----------------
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

  // ---------------- AXI4 Slave MMIO (from NoC Node 1,0 Target NI) ----------------
  input  logic                s_axi_awvalid,
  output logic                s_axi_awready,
  input  logic [63:0]         s_axi_awaddr,
  input  logic [SLV_ID_W-1:0] s_axi_awid,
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
  output logic [SLV_ID_W-1:0] s_axi_bid,
  output logic [1:0]          s_axi_bresp,

  input  logic                s_axi_arvalid,
  output logic                s_axi_arready,
  input  logic [63:0]         s_axi_araddr,
  input  logic [SLV_ID_W-1:0] s_axi_arid,
  input  logic [7:0]          s_axi_arlen,
  input  logic [2:0]          s_axi_arsize,
  input  logic [1:0]          s_axi_arburst,

  output logic                s_axi_rvalid,
  input  logic                s_axi_rready,
  output logic [255:0]        s_axi_rdata,
  output logic                s_axi_rlast,
  output logic [SLV_ID_W-1:0] s_axi_rid,
  output logic [1:0]          s_axi_rresp,

  output logic                irq_done
);
  localparam int unsigned VX_ADDR_W = `VX_CFG_MEM_ADDR_WIDTH;

  // Vortex_axi array ports (1 bank)
  wire                  vx_awvalid [1];
  wire                  vx_awready [1];
  wire [VX_ADDR_W-1:0]  vx_awaddr  [1];
  wire [MST_ID_W-1:0]   vx_awid    [1];
  wire [7:0]            vx_awlen   [1];
  wire [2:0]            vx_awsize  [1];
  wire [1:0]            vx_awburst [1];
  wire [1:0]            vx_awlock  [1];
  wire [3:0]            vx_awcache [1];
  wire [2:0]            vx_awprot  [1];
  wire [3:0]            vx_awqos   [1];
  wire [3:0]            vx_awregion[1];

  wire                  vx_wvalid  [1];
  wire                  vx_wready  [1];
  wire [255:0]          vx_wdata   [1];
  wire [31:0]           vx_wstrb   [1];
  wire                  vx_wlast   [1];

  wire                  vx_bvalid  [1];
  wire                  vx_bready  [1];
  wire [MST_ID_W-1:0]   vx_bid     [1];
  wire [1:0]            vx_bresp   [1];

  wire                  vx_arvalid [1];
  wire                  vx_arready [1];
  wire [VX_ADDR_W-1:0]  vx_araddr  [1];
  wire [MST_ID_W-1:0]   vx_arid    [1];
  wire [7:0]            vx_arlen   [1];
  wire [2:0]            vx_arsize  [1];
  wire [1:0]            vx_arburst [1];
  wire [1:0]            vx_arlock  [1];
  wire [3:0]            vx_arcache [1];
  wire [2:0]            vx_arprot  [1];
  wire [3:0]            vx_arqos   [1];
  wire [3:0]            vx_arregion[1];

  wire                  vx_rvalid  [1];
  wire                  vx_rready  [1];
  wire [255:0]          vx_rdata   [1];
  wire                  vx_rlast   [1];
  wire [MST_ID_W-1:0]   vx_rid     [1];
  wire [1:0]            vx_rresp   [1];

  assign m_axi_awvalid = vx_awvalid[0];
  assign vx_awready[0] = m_axi_awready;
  assign m_axi_awaddr  = 64'(vx_awaddr[0]);
  assign m_axi_awid    = vx_awid[0];
  assign m_axi_awlen   = vx_awlen[0];
  assign m_axi_awsize  = vx_awsize[0];
  assign m_axi_awburst = vx_awburst[0];

  assign m_axi_wvalid  = vx_wvalid[0];
  assign vx_wready[0]  = m_axi_wready;
  assign m_axi_wdata   = vx_wdata[0];
  assign m_axi_wstrb   = vx_wstrb[0];
  assign m_axi_wlast   = vx_wlast[0];

  assign vx_bvalid[0]  = m_axi_bvalid;
  assign m_axi_bready  = vx_bready[0];
  assign vx_bid[0]     = m_axi_bid;
  assign vx_bresp[0]   = m_axi_bresp;

  assign m_axi_arvalid = vx_arvalid[0];
  assign vx_arready[0] = m_axi_arready;
  assign m_axi_araddr  = 64'(vx_araddr[0]);
  assign m_axi_arid    = vx_arid[0];
  assign m_axi_arlen   = vx_arlen[0];
  assign m_axi_arsize  = vx_arsize[0];
  assign m_axi_arburst = vx_arburst[0];

  assign vx_rvalid[0]  = m_axi_rvalid;
  assign m_axi_rready  = vx_rready[0];
  assign vx_rdata[0]   = m_axi_rdata;
  assign vx_rlast[0]   = m_axi_rlast;
  assign vx_rid[0]     = m_axi_rid;
  assign vx_rresp[0]   = m_axi_rresp;

  // DCR + Launch Control Signals
  logic                         vx_sw_reset;
  logic                         vx_dcr_req_valid;
  logic                         vx_dcr_req_rw;
  logic [VX_DCR_ADDR_WIDTH-1:0] vx_dcr_req_addr;
  logic [VX_DCR_DATA_WIDTH-1:0] vx_dcr_req_data;
  wire                          vx_dcr_rsp_valid;
  wire  [VX_DCR_DATA_WIDTH-1:0] vx_dcr_rsp_data;
  logic                         vx_start_pulse;
  wire                          vx_busy;

  Vortex_axi #(
    .AXI_DATA_WIDTH (256),
    .AXI_ADDR_WIDTH (VX_ADDR_W),
    .AXI_TID_WIDTH  (MST_ID_W),
    .AXI_NUM_BANKS  (1)
  ) u_vortex_axi (
    .clk           (clk),
    .reset         (!rst_n || vx_sw_reset),

    .m_axi_awvalid (vx_awvalid),
    .m_axi_awready (vx_awready),
    .m_axi_awaddr  (vx_awaddr),
    .m_axi_awid    (vx_awid),
    .m_axi_awlen   (vx_awlen),
    .m_axi_awsize  (vx_awsize),
    .m_axi_awburst (vx_awburst),
    .m_axi_awlock  (vx_awlock),
    .m_axi_awcache (vx_awcache),
    .m_axi_awprot  (vx_awprot),
    .m_axi_awqos   (vx_awqos),
    .m_axi_awregion(vx_awregion),

    .m_axi_wvalid  (vx_wvalid),
    .m_axi_wready  (vx_wready),
    .m_axi_wdata   (vx_wdata),
    .m_axi_wstrb   (vx_wstrb),
    .m_axi_wlast   (vx_wlast),

    .m_axi_bvalid  (vx_bvalid),
    .m_axi_bready  (vx_bready),
    .m_axi_bid     (vx_bid),
    .m_axi_bresp   (vx_bresp),

    .m_axi_arvalid (vx_arvalid),
    .m_axi_arready (vx_arready),
    .m_axi_araddr  (vx_araddr),
    .m_axi_arid    (vx_arid),
    .m_axi_arlen   (vx_arlen),
    .m_axi_arsize  (vx_arsize),
    .m_axi_arburst (vx_arburst),
    .m_axi_arlock  (vx_arlock),
    .m_axi_arcache (vx_arcache),
    .m_axi_arprot  (vx_arprot),
    .m_axi_arqos   (vx_arqos),
    .m_axi_arregion(vx_arregion),

    .m_axi_rvalid  (vx_rvalid),
    .m_axi_rready  (vx_rready),
    .m_axi_rdata   (vx_rdata),
    .m_axi_rlast   (vx_rlast),
    .m_axi_rid     (vx_rid),
    .m_axi_rresp   (vx_rresp),

    .dcr_req_valid (vx_dcr_req_valid),
    .dcr_req_rw    (vx_dcr_req_rw),
    .dcr_req_addr  (vx_dcr_req_addr),
    .dcr_req_data  (vx_dcr_req_data),
    .dcr_rsp_valid (vx_dcr_rsp_valid),
    .dcr_rsp_data  (vx_dcr_rsp_data),

    .start         (vx_start_pulse),
    .busy          (vx_busy)
  );

  // ---------------- Launch FSM & Telemetry ----------------
  typedef enum logic [1:0] { VX_IDLE, VX_WAIT_BUSY, VX_RUNNING } vx_fsm_t;
  vx_fsm_t     vx_fsm;
  logic [11:0] wait_busy_cnt;
  logic        done_r;
  logic        launched_r;
  logic        irq_en_r;
  logic [63:0] gpu_cycles_r;
  logic [31:0] dcr_shadow [64];

  wire status_busy = (vx_fsm != VX_IDLE) || vx_busy;
  assign irq_done  = irq_en_r && done_r;

  // ---------------- AXI4 Slave MMIO ----------------
  typedef enum logic [1:0] { WR_IDLE, WR_DATA, WR_RESP } wr_state_t;
  wr_state_t           wr_state;
  logic [63:0]         wr_addr_r;
  logic [SLV_ID_W-1:0] wr_id_r;

  assign s_axi_awready = (wr_state == WR_IDLE);
  assign s_axi_wready  = (wr_state == WR_DATA);
  assign s_axi_bvalid  = (wr_state == WR_RESP);
  assign s_axi_bid     = wr_id_r;
  assign s_axi_bresp   = 2'b00;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_state         <= WR_IDLE;
      wr_addr_r        <= 64'd0;
      wr_id_r          <= '0;
      vx_sw_reset      <= 1'b0;
      vx_dcr_req_valid <= 1'b0;
      vx_dcr_req_rw    <= 1'b0;
      vx_dcr_req_addr  <= '0;
      vx_dcr_req_data  <= '0;
      vx_start_pulse   <= 1'b0;
      vx_fsm           <= VX_IDLE;
      wait_busy_cnt    <= 12'd0;
      done_r           <= 1'b0;
      launched_r       <= 1'b0;
      irq_en_r         <= 1'b0;
      gpu_cycles_r     <= 64'd0;
      for (int i = 0; i < 64; i++) dcr_shadow[i] <= 32'd0;
    end else begin
      vx_dcr_req_valid <= 1'b0;
      vx_start_pulse   <= 1'b0;

      // Launch FSM progression
      case (vx_fsm)
        VX_WAIT_BUSY: begin
          gpu_cycles_r <= gpu_cycles_r + 64'd1;
          if (vx_busy) begin
            vx_fsm <= VX_RUNNING;
          end else if (wait_busy_cnt >= 12'd1024) begin
            done_r <= 1'b1;
            vx_fsm <= VX_IDLE;
          end else begin
            wait_busy_cnt <= wait_busy_cnt + 12'd1;
          end
        end
        VX_RUNNING: begin
          gpu_cycles_r <= gpu_cycles_r + 64'd1;
          if (!vx_busy) begin
            done_r <= 1'b1;
            vx_fsm <= VX_IDLE;
          end
        end
        default: ;
      endcase

      // AXI Write handling
      case (wr_state)
        WR_IDLE: begin
          if (s_axi_awvalid) begin
            wr_addr_r <= s_axi_awaddr;
            wr_id_r   <= s_axi_awid;
            wr_state  <= WR_DATA;
          end
        end
        WR_DATA: begin
          if (s_axi_wvalid) begin
            automatic logic [15:0] off    = wr_addr_r[15:0];
            automatic logic [63:0] wval64 = s_axi_wdata[(wr_addr_r[4:3] * 64) +: 64];
            automatic logic [31:0] wval32 = s_axi_wdata[(wr_addr_r[4:2] * 32) +: 32];

            if (off == 16'h0000) begin
              // VX_CTRL: bit0=START, bit1=SW_RESET
              vx_sw_reset <= wval64[1];
              if (wval64[0] && !wval64[1] && (vx_fsm == VX_IDLE)) begin
                vx_start_pulse <= 1'b1;
                done_r         <= 1'b0;
                launched_r     <= 1'b1;
                gpu_cycles_r   <= 64'd0;
                wait_busy_cnt  <= 12'd0;
                vx_fsm         <= VX_WAIT_BUSY;
              end
            end else if (off == 16'h0018) begin
              irq_en_r <= wval64[0];
            end else if (off >= 16'h1000 && off < 16'h2000) begin
              automatic logic [11:0] dcr_idx = {2'b00, off[11:2]};
              vx_dcr_req_valid <= 1'b1;
              vx_dcr_req_rw    <= 1'b1;
              vx_dcr_req_addr  <= VX_DCR_ADDR_WIDTH'(dcr_idx);
              vx_dcr_req_data  <= wval32;
              if (dcr_idx < 12'd64) begin
                dcr_shadow[dcr_idx[5:0]] <= wval32;
              end
            end

            if (s_axi_wlast) begin
              wr_state <= WR_RESP;
            end
          end
        end
        WR_RESP: begin
          if (s_axi_bready) begin
            wr_state <= WR_IDLE;
          end
        end
        default: wr_state <= WR_IDLE;
      endcase
    end
  end

  // Read channel
  typedef enum logic { RD_IDLE, RD_RESP } rd_state_t;
  rd_state_t           rd_state;
  logic [SLV_ID_W-1:0] rd_id_r;
  logic [63:0]         rd_val_r;

  assign s_axi_arready = (rd_state == RD_IDLE);
  assign s_axi_rvalid  = (rd_state == RD_RESP);
  assign s_axi_rid     = rd_id_r;
  assign s_axi_rlast   = 1'b1;
  assign s_axi_rresp   = 2'b00;
  assign s_axi_rdata   = {4{rd_val_r}};

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rd_state <= RD_IDLE;
      rd_id_r  <= '0;
      rd_val_r <= 64'd0;
    end else begin
      if (rd_state == RD_IDLE) begin
        if (s_axi_arvalid) begin
          automatic logic [15:0] off = {s_axi_araddr[15:3], 3'b000};
          rd_id_r  <= s_axi_arid;
          rd_state <= RD_RESP;
          if (off == 16'h0000) begin
            rd_val_r <= {62'd0, vx_sw_reset, 1'b0};
          end else if (off == 16'h0008) begin
            rd_val_r <= {61'd0, launched_r, done_r, status_busy};
          end else if (off == 16'h0010) begin
            rd_val_r <= gpu_cycles_r;
          end else if (off == 16'h0018) begin
            rd_val_r <= {63'd0, irq_en_r};
          end else if (off >= 16'h1000 && off < 16'h2000) begin
            automatic logic [11:0] dcr_lo = {2'b00, s_axi_araddr[11:3], 1'b0};
            automatic logic [31:0] lo = (dcr_lo < 12'd64) ? dcr_shadow[dcr_lo[5:0]] : 32'd0;
            automatic logic [31:0] hi = ((dcr_lo + 12'd1) < 12'd64) ? dcr_shadow[dcr_lo[5:0] + 6'd1] : 32'd0;
            rd_val_r <= {hi, lo};
          end else begin
            rd_val_r <= 64'd0;
          end
        end
      end else begin
        if (s_axi_rready) begin
          rd_state <= RD_IDLE;
        end
      end
    end
  end
endmodule
