// AXI4 Initiator Network Interface (256-bit AXI4 Slave -> Dual-VN Mesh NoC)
module soc_axi_ni_mst
  import soc_arch_pkg::*;
  import soc_noc_pkg::*;
#(
  parameter logic [1:0]  SRC_X    = 2'd0,
  parameter logic [1:0]  SRC_Y    = 2'd0,
  parameter int unsigned AXI_ID_W = 16
) (
  input  logic clk,
  input  logic rst_n,

  // AXI4 Slave interface (connected to CPU or Vortex Master)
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

  // NoC Local Ports (VN_REQ out, VN_RSP in)
  output logic      req_out_valid,
  input  logic      req_out_ready,
  output noc_flit_t req_out_flit,

  input  logic      rsp_in_valid,
  output logic      rsp_in_ready,
  input  noc_flit_t rsp_in_flit
);
  typedef struct packed {
    logic [63:0] addr;
    logic [15:0] id;
    logic [7:0]  len;
    logic [2:0]  size;
    logic [1:0]  burst;
  } ax_req_t;

  typedef struct packed {
    logic [255:0] data;
    logic [31:0]  strb;
    logic         last;
  } w_beat_t;

  ax_req_t ar_in_pkt, ar_q_pkt;
  logic    ar_q_valid, ar_q_ready;
  assign ar_in_pkt = '{
    addr:  s_axi_araddr,
    id:    16'(s_axi_arid),
    len:   s_axi_arlen,
    size:  s_axi_arsize,
    burst: s_axi_arburst
  };
  soc_noc_fifo #(.DATA_W($bits(ax_req_t)), .DEPTH(8)) u_ar_fifo (
    .clk(clk), .rst_n(rst_n),
    .in_valid(s_axi_arvalid), .in_ready(s_axi_arready), .in_data(ar_in_pkt),
    .out_valid(ar_q_valid),   .out_ready(ar_q_ready),   .out_data(ar_q_pkt)
  );

  ax_req_t aw_in_pkt, aw_q_pkt;
  logic    aw_q_valid, aw_q_ready;
  assign aw_in_pkt = '{
    addr:  s_axi_awaddr,
    id:    16'(s_axi_awid),
    len:   s_axi_awlen,
    size:  s_axi_awsize,
    burst: s_axi_awburst
  };
  soc_noc_fifo #(.DATA_W($bits(ax_req_t)), .DEPTH(8)) u_aw_fifo (
    .clk(clk), .rst_n(rst_n),
    .in_valid(s_axi_awvalid), .in_ready(s_axi_awready), .in_data(aw_in_pkt),
    .out_valid(aw_q_valid),   .out_ready(aw_q_ready),   .out_data(aw_q_pkt)
  );

  w_beat_t w_in_pkt, w_q_pkt;
  logic    w_q_valid, w_q_ready;
  assign w_in_pkt = '{
    data: s_axi_wdata,
    strb: s_axi_wstrb,
    last: s_axi_wlast
  };
  soc_noc_fifo #(.DATA_W($bits(w_beat_t)), .DEPTH(16)) u_w_fifo (
    .clk(clk), .rst_n(rst_n),
    .in_valid(s_axi_wvalid), .in_ready(s_axi_wready), .in_data(w_in_pkt),
    .out_valid(w_q_valid),   .out_ready(w_q_ready),   .out_data(w_q_pkt)
  );

  // TX FSM: packetize AR and AW+W onto VN_REQ
  typedef enum logic { TX_IDLE, TX_SEND_W } tx_state_t;
  tx_state_t  tx_state;
  logic       tx_rr; // 0: prefer AR, 1: prefer AW
  logic [8:0] w_beats_rem;
  logic [1:0] w_dst_x, w_dst_y;

  logic [1:0] ar_dst_x, ar_dst_y;
  logic [1:0] aw_dst_x, aw_dst_y;
  always_comb begin
    decode_addr_to_coord(ar_q_pkt.addr, ar_dst_x, ar_dst_y);
    decode_addr_to_coord(aw_q_pkt.addr, aw_dst_x, aw_dst_y);
  end

  wire aw_ready_pair = aw_q_valid && w_q_valid;
  wire pick_ar = (tx_state == TX_IDLE) && ar_q_valid && (!aw_ready_pair || !tx_rr);
  wire pick_aw = (tx_state == TX_IDLE) && aw_ready_pair && (!ar_q_valid || tx_rr);

  always_comb begin
    req_out_valid = 1'b0;
    req_out_flit  = '0;
    ar_q_ready    = 1'b0;
    aw_q_ready    = 1'b0;
    w_q_ready     = 1'b0;

    if (tx_state == TX_IDLE) begin
      if (pick_ar) begin
        req_out_valid          = 1'b1;
        req_out_flit.head      = 1'b1;
        req_out_flit.tail      = 1'b1;
        req_out_flit.src_x     = SRC_X;
        req_out_flit.src_y     = SRC_Y;
        req_out_flit.dst_x     = ar_dst_x;
        req_out_flit.dst_y     = ar_dst_y;
        req_out_flit.msg_type  = MSG_AR;
        req_out_flit.axi_id    = ar_q_pkt.id;
        req_out_flit.axi_len   = ar_q_pkt.len;
        req_out_flit.axi_size  = ar_q_pkt.size;
        req_out_flit.axi_burst = ar_q_pkt.burst;
        req_out_flit.addr      = ar_q_pkt.addr;
        ar_q_ready             = req_out_ready;
      end else if (pick_aw) begin
        req_out_valid          = 1'b1;
        req_out_flit.head      = 1'b1;
        req_out_flit.tail      = 1'b0;
        req_out_flit.src_x     = SRC_X;
        req_out_flit.src_y     = SRC_Y;
        req_out_flit.dst_x     = aw_dst_x;
        req_out_flit.dst_y     = aw_dst_y;
        req_out_flit.msg_type  = MSG_AW_W;
        req_out_flit.axi_id    = aw_q_pkt.id;
        req_out_flit.axi_len   = aw_q_pkt.len;
        req_out_flit.axi_size  = aw_q_pkt.size;
        req_out_flit.axi_burst = aw_q_pkt.burst;
        req_out_flit.addr      = aw_q_pkt.addr;
        aw_q_ready             = req_out_ready;
      end
    end else begin
      req_out_valid         = w_q_valid;
      req_out_flit.head     = 1'b0;
      req_out_flit.tail     = (w_beats_rem == 9'd1) || w_q_pkt.last;
      req_out_flit.src_x    = SRC_X;
      req_out_flit.src_y    = SRC_Y;
      req_out_flit.dst_x    = w_dst_x;
      req_out_flit.dst_y    = w_dst_y;
      req_out_flit.msg_type = MSG_AW_W;
      req_out_flit.wstrb    = w_q_pkt.strb;
      req_out_flit.data     = w_q_pkt.data;
      w_q_ready             = req_out_ready;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      tx_state    <= TX_IDLE;
      tx_rr       <= 1'b0;
      w_beats_rem <= 9'd0;
      w_dst_x     <= 2'd0;
      w_dst_y     <= 2'd0;
    end else begin
      if (tx_state == TX_IDLE) begin
        if (pick_ar && req_out_ready) begin
          tx_rr <= 1'b1;
        end else if (pick_aw && req_out_ready) begin
          tx_rr       <= 1'b0;
          tx_state    <= TX_SEND_W;
          w_beats_rem <= 9'(aw_q_pkt.len) + 9'd1;
          w_dst_x     <= aw_dst_x;
          w_dst_y     <= aw_dst_y;
        end
      end else if (w_q_valid && req_out_ready) begin
        if (w_beats_rem == 9'd1 || w_q_pkt.last) begin
          tx_state <= TX_IDLE;
        end
        w_beats_rem <= w_beats_rem - 9'd1;
      end
    end
  end

  // RX FSM: depacketize MSG_R and MSG_B from VN_RSP
  typedef enum logic { RX_IDLE, RX_R_DATA } rx_state_t;
  rx_state_t rx_state;
  logic [15:0] rx_rid_r;

  always_comb begin
    s_axi_bvalid = 1'b0;
    s_axi_bid    = '0;
    s_axi_bresp  = 2'b00;
    s_axi_rvalid = 1'b0;
    s_axi_rdata  = 256'd0;
    s_axi_rlast  = 1'b0;
    s_axi_rid    = '0;
    s_axi_rresp  = 2'b00;
    rsp_in_ready = 1'b0;

    if (rx_state == RX_IDLE) begin
      if (rsp_in_valid) begin
        if (rsp_in_flit.msg_type == MSG_B) begin
          s_axi_bvalid = 1'b1;
          s_axi_bid    = AXI_ID_W'(rsp_in_flit.axi_id);
          s_axi_bresp  = rsp_in_flit.resp;
          rsp_in_ready = s_axi_bready;
        end else if (rsp_in_flit.msg_type == MSG_R) begin
          // Consume R header flit in 1 cycle
          rsp_in_ready = 1'b1;
        end else begin
          rsp_in_ready = 1'b1;
        end
      end
    end else begin
      s_axi_rvalid = rsp_in_valid;
      s_axi_rdata  = rsp_in_flit.data;
      s_axi_rlast  = rsp_in_flit.tail;
      s_axi_rid    = AXI_ID_W'(rx_rid_r);
      s_axi_rresp  = rsp_in_flit.resp;
      rsp_in_ready = s_axi_rready;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rx_state <= RX_IDLE;
      rx_rid_r <= 16'd0;
    end else begin
      if (rx_state == RX_IDLE) begin
        if (rsp_in_valid && rsp_in_flit.msg_type == MSG_R) begin
          rx_rid_r <= rsp_in_flit.axi_id;
          rx_state <= RX_R_DATA;
        end
      end else begin
        if (rsp_in_valid && s_axi_rready && rsp_in_flit.tail) begin
          rx_state <= RX_IDLE;
        end
      end
    end
  end
endmodule
