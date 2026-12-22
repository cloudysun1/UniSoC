// AXI4 Target Network Interface (Dual-VN Mesh NoC -> 256-bit AXI4 Master)
// Encodes {src_y[1:0], src_x[1:0], orig_id[15:0]} into 20-bit target AXI ID
module soc_axi_ni_slv
  import soc_arch_pkg::*;
  import soc_noc_pkg::*;
#(
  parameter logic [1:0]  DST_X      = 2'd0,
  parameter logic [1:0]  DST_Y      = 2'd0,
  parameter int unsigned SLV_ID_W   = 20
) (
  input  logic clk,
  input  logic rst_n,

  // NoC Local Ports (VN_REQ in, VN_RSP out)
  input  logic      req_in_valid,
  output logic      req_in_ready,
  input  noc_flit_t req_in_flit,

  output logic      rsp_out_valid,
  input  logic      rsp_out_ready,
  output noc_flit_t rsp_out_flit,

  // AXI4 Master interface (connected to Slave: DRAM / Periph / Vortex MMIO)
  output logic                m_axi_awvalid,
  input  logic                m_axi_awready,
  output logic [63:0]         m_axi_awaddr,
  output logic [SLV_ID_W-1:0] m_axi_awid,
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
  input  logic [SLV_ID_W-1:0] m_axi_bid,
  input  logic [1:0]          m_axi_bresp,

  output logic                m_axi_arvalid,
  input  logic                m_axi_arready,
  output logic [63:0]         m_axi_araddr,
  output logic [SLV_ID_W-1:0] m_axi_arid,
  output logic [7:0]          m_axi_arlen,
  output logic [2:0]          m_axi_arsize,
  output logic [1:0]          m_axi_arburst,

  input  logic                m_axi_rvalid,
  output logic                m_axi_rready,
  input  logic [255:0]        m_axi_rdata,
  input  logic                m_axi_rlast,
  input  logic [SLV_ID_W-1:0] m_axi_rid,
  input  logic [1:0]          m_axi_rresp
);
  // Request channel depacketizer (VN_REQ -> AXI AR / AW+W)
  typedef enum logic { REQ_IDLE, REQ_W_DATA } req_state_t;
  req_state_t req_state;

  always_comb begin
    m_axi_arvalid = 1'b0;
    m_axi_araddr  = req_in_flit.addr;
    m_axi_arid    = {req_in_flit.src_y, req_in_flit.src_x, req_in_flit.axi_id};
    m_axi_arlen   = req_in_flit.axi_len;
    m_axi_arsize  = req_in_flit.axi_size;
    m_axi_arburst = req_in_flit.axi_burst;

    m_axi_awvalid = 1'b0;
    m_axi_awaddr  = req_in_flit.addr;
    m_axi_awid    = {req_in_flit.src_y, req_in_flit.src_x, req_in_flit.axi_id};
    m_axi_awlen   = req_in_flit.axi_len;
    m_axi_awsize  = req_in_flit.axi_size;
    m_axi_awburst = req_in_flit.axi_burst;

    m_axi_wvalid  = 1'b0;
    m_axi_wdata   = req_in_flit.data;
    m_axi_wstrb   = req_in_flit.wstrb;
    m_axi_wlast   = req_in_flit.tail;

    req_in_ready  = 1'b0;

    if (req_state == REQ_IDLE) begin
      if (req_in_valid) begin
        if (req_in_flit.msg_type == MSG_AR) begin
          m_axi_arvalid = 1'b1;
          req_in_ready  = m_axi_arready;
        end else if (req_in_flit.msg_type == MSG_AW_W) begin
          m_axi_awvalid = 1'b1;
          req_in_ready  = m_axi_awready;
        end else begin
          req_in_ready  = 1'b1;
        end
      end
    end else begin
      m_axi_wvalid = req_in_valid;
      req_in_ready = m_axi_wready;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      req_state <= REQ_IDLE;
    end else begin
      if (req_state == REQ_IDLE) begin
        if (req_in_valid && req_in_flit.msg_type == MSG_AW_W && m_axi_awready) begin
          req_state <= REQ_W_DATA;
        end
      end else begin
        if (req_in_valid && m_axi_wready && req_in_flit.tail) begin
          req_state <= REQ_IDLE;
        end
      end
    end
  end

  // Response channel packetizer (AXI R / B -> VN_RSP)
  typedef enum logic { RSP_IDLE, RSP_R_DATA } rsp_state_t;
  rsp_state_t rsp_state;
  logic       rsp_rr;

  wire pick_r_hdr = (rsp_state == RSP_IDLE) && m_axi_rvalid && (!m_axi_bvalid || !rsp_rr);
  wire pick_b     = (rsp_state == RSP_IDLE) && m_axi_bvalid && (!m_axi_rvalid || rsp_rr);

  always_comb begin
    rsp_out_valid = 1'b0;
    rsp_out_flit  = '0;
    m_axi_bready  = 1'b0;
    m_axi_rready  = 1'b0;

    if (rsp_state == RSP_IDLE) begin
      if (pick_r_hdr) begin
        rsp_out_valid         = 1'b1;
        rsp_out_flit.head     = 1'b1;
        rsp_out_flit.tail     = 1'b0;
        rsp_out_flit.src_x    = DST_X;
        rsp_out_flit.src_y    = DST_Y;
        rsp_out_flit.dst_x    = m_axi_rid[17:16];
        rsp_out_flit.dst_y    = m_axi_rid[19:18];
        rsp_out_flit.msg_type = MSG_R;
        rsp_out_flit.axi_id   = m_axi_rid[15:0];
        // Header flit does not consume m_axi_rvalid beat yet
      end else if (pick_b) begin
        rsp_out_valid         = 1'b1;
        rsp_out_flit.head     = 1'b1;
        rsp_out_flit.tail     = 1'b1;
        rsp_out_flit.src_x    = DST_X;
        rsp_out_flit.src_y    = DST_Y;
        rsp_out_flit.dst_x    = m_axi_bid[17:16];
        rsp_out_flit.dst_y    = m_axi_bid[19:18];
        rsp_out_flit.msg_type = MSG_B;
        rsp_out_flit.axi_id   = m_axi_bid[15:0];
        rsp_out_flit.resp     = m_axi_bresp;
        m_axi_bready          = rsp_out_ready;
      end
    end else begin
      rsp_out_valid         = m_axi_rvalid;
      rsp_out_flit.head     = 1'b0;
      rsp_out_flit.tail     = m_axi_rlast;
      rsp_out_flit.src_x    = DST_X;
      rsp_out_flit.src_y    = DST_Y;
      rsp_out_flit.dst_x    = m_axi_rid[17:16];
      rsp_out_flit.dst_y    = m_axi_rid[19:18];
      rsp_out_flit.msg_type = MSG_R;
      rsp_out_flit.axi_id   = m_axi_rid[15:0];
      rsp_out_flit.resp     = m_axi_rresp;
      rsp_out_flit.data     = m_axi_rdata;
      m_axi_rready          = rsp_out_ready;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rsp_state <= RSP_IDLE;
      rsp_rr    <= 1'b0;
    end else begin
      if (rsp_state == RSP_IDLE) begin
        if (pick_r_hdr && rsp_out_ready) begin
          rsp_rr    <= 1'b1;
          rsp_state <= RSP_R_DATA;
        end else if (pick_b && rsp_out_ready) begin
          rsp_rr <= 1'b0;
        end
      end else begin
        if (m_axi_rvalid && rsp_out_ready && m_axi_rlast) begin
          rsp_state <= RSP_IDLE;
        end
      end
    end
  end
endmodule
