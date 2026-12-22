// Shared Main Memory Controller (Node 1,1):
// 256-bit AXI4 Slave backed by DPI-C 512MB DRAM buffer with deterministic DRAM_LATENCY_CYCLES pipeline
module soc_axi_ram
  import soc_arch_pkg::*;
#(
  parameter int unsigned AXI_ID_W     = 20,
  parameter int unsigned LATENCY_CYC  = DRAM_LATENCY,
  parameter int unsigned MAX_OUT      = 8
) (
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
  import "DPI-C" function void dpi_dram_read256(input longint unsigned addr, output bit [255:0] data);
  import "DPI-C" function void dpi_dram_write256(input longint unsigned addr, input bit [255:0] data, input int unsigned wstrb);

  // MAX_OUT is parameterized above (default 8; 64 for Kunminghu V3 OpenNCB)

  // ---------------- Read Engine (pipelined latency queue) ----------------
  typedef struct packed {
    logic                valid;
    logic [63:0]         addr;
    logic [AXI_ID_W-1:0] id;
    logic [7:0]          len;
    logic [7:0]          beat;
    logic [7:0]          countdown;
  } rd_slot_t;

  rd_slot_t rd_slots [MAX_OUT];
  logic [$clog2(MAX_OUT)-1:0] rd_wr_ptr, rd_rd_ptr;
  logic [$clog2(MAX_OUT):0]   rd_count;

  assign s_axi_arready = (rd_count < ($clog2(MAX_OUT)+1)'(MAX_OUT));

  wire rd_head_ready = rd_slots[rd_rd_ptr].valid && (rd_slots[rd_rd_ptr].countdown == 8'd0);
  assign s_axi_rvalid = rd_head_ready;
  assign s_axi_rid    = rd_slots[rd_rd_ptr].id;
  assign s_axi_rlast  = (rd_slots[rd_rd_ptr].beat == rd_slots[rd_rd_ptr].len);
  assign s_axi_rresp  = 2'b00;

  bit [255:0] dpi_rdata;
  always_comb begin
    dpi_rdata = 256'd0;
    if (rd_head_ready) begin
      dpi_dram_read256({rd_slots[rd_rd_ptr].addr[63:5], 5'b0} + 64'(rd_slots[rd_rd_ptr].beat) * 64'd32, dpi_rdata);
    end
  end
  assign s_axi_rdata = dpi_rdata;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (int i = 0; i < MAX_OUT; i++) rd_slots[i] <= '0;
      rd_wr_ptr          <= '0;
      rd_rd_ptr          <= '0;
      rd_count           <= '0;
      stat_mem_read_reqs <= 64'd0;
    end else begin
      automatic logic do_ar = s_axi_arvalid && s_axi_arready;
      automatic logic do_r_last = s_axi_rvalid && s_axi_rready && s_axi_rlast;

      for (int i = 0; i < MAX_OUT; i++) begin
        if (rd_slots[i].valid && rd_slots[i].countdown > 8'd0) begin
          rd_slots[i].countdown <= rd_slots[i].countdown - 8'd1;
        end
      end

      if (do_ar) begin
        rd_slots[rd_wr_ptr].valid     <= 1'b1;
        rd_slots[rd_wr_ptr].addr      <= s_axi_araddr;
        rd_slots[rd_wr_ptr].id        <= s_axi_arid;
        rd_slots[rd_wr_ptr].len       <= s_axi_arlen;
        rd_slots[rd_wr_ptr].beat      <= 8'd0;
        rd_slots[rd_wr_ptr].countdown <= 8'(LATENCY_CYC);
        rd_wr_ptr <= (rd_wr_ptr == ($clog2(MAX_OUT))'(MAX_OUT - 1)) ? '0 : (rd_wr_ptr + 1'b1);
        stat_mem_read_reqs <= stat_mem_read_reqs + 64'd1;
      end

      if (s_axi_rvalid && s_axi_rready) begin
        if (s_axi_rlast) begin
          rd_slots[rd_rd_ptr].valid <= 1'b0;
          rd_rd_ptr <= (rd_rd_ptr == ($clog2(MAX_OUT))'(MAX_OUT - 1)) ? '0 : (rd_rd_ptr + 1'b1);
        end else begin
          rd_slots[rd_rd_ptr].beat <= rd_slots[rd_rd_ptr].beat + 8'd1;
        end
      end

      case ({do_ar, do_r_last})
        2'b10:   rd_count <= rd_count + 1'b1;
        2'b01:   rd_count <= rd_count - 1'b1;
        default: rd_count <= rd_count;
      endcase
    end
  end

  // ---------------- Write Engine (AW -> W beats -> LATENCY -> B) ----------------
  typedef enum logic { WR_IDLE, WR_DATA } wr_state_t;
  wr_state_t           wr_state;
  logic [63:0]         wr_addr_r;
  logic [AXI_ID_W-1:0] wr_id_r;
  logic [7:0]          wr_beat_r;

  typedef struct packed {
    logic                valid;
    logic [AXI_ID_W-1:0] id;
    logic [7:0]          countdown;
  } b_slot_t;

  b_slot_t b_slots [MAX_OUT];
  logic [$clog2(MAX_OUT)-1:0] b_wr_ptr, b_rd_ptr;
  logic [$clog2(MAX_OUT):0]   b_count;

  assign s_axi_awready = (wr_state == WR_IDLE) && (b_count < ($clog2(MAX_OUT)+1)'(MAX_OUT));
  assign s_axi_wready  = (wr_state == WR_DATA);
  assign s_axi_bvalid  = b_slots[b_rd_ptr].valid && (b_slots[b_rd_ptr].countdown == 8'd0);
  assign s_axi_bid     = b_slots[b_rd_ptr].id;
  assign s_axi_bresp   = 2'b00;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_state            <= WR_IDLE;
      wr_addr_r           <= 64'd0;
      wr_id_r             <= '0;
      wr_beat_r           <= 8'd0;
      for (int i = 0; i < MAX_OUT; i++) b_slots[i] <= '0;
      b_wr_ptr            <= '0;
      b_rd_ptr            <= '0;
      b_count             <= '0;
      stat_mem_write_reqs <= 64'd0;
    end else begin
      automatic logic do_b_push = 1'b0;
      automatic logic do_b_pop  = s_axi_bvalid && s_axi_bready;

      for (int i = 0; i < MAX_OUT; i++) begin
        if (b_slots[i].valid && b_slots[i].countdown > 8'd0) begin
          b_slots[i].countdown <= b_slots[i].countdown - 8'd1;
        end
      end

      if (wr_state == WR_IDLE) begin
        if (s_axi_awvalid && s_axi_awready) begin
          wr_addr_r           <= s_axi_awaddr;
          wr_id_r             <= s_axi_awid;
          wr_beat_r           <= 8'd0;
          wr_state            <= WR_DATA;
          stat_mem_write_reqs <= stat_mem_write_reqs + 64'd1;
        end
      end else begin
        if (s_axi_wvalid && s_axi_wready) begin
          dpi_dram_write256(
            {wr_addr_r[63:5], 5'b0} + 64'(wr_beat_r) * 64'd32,
            s_axi_wdata,
            s_axi_wstrb
          );
          wr_beat_r <= wr_beat_r + 8'd1;
          if (s_axi_wlast) begin
            wr_state                   <= WR_IDLE;
            b_slots[b_wr_ptr].valid     <= 1'b1;
            b_slots[b_wr_ptr].id        <= wr_id_r;
            b_slots[b_wr_ptr].countdown <= 8'(LATENCY_CYC);
            b_wr_ptr  <= (b_wr_ptr == ($clog2(MAX_OUT))'(MAX_OUT - 1)) ? '0 : (b_wr_ptr + 1'b1);
            do_b_push = 1'b1;
          end
        end
      end

      if (do_b_pop) begin
        b_slots[b_rd_ptr].valid <= 1'b0;
        b_rd_ptr <= (b_rd_ptr == ($clog2(MAX_OUT))'(MAX_OUT - 1)) ? '0 : (b_rd_ptr + 1'b1);
      end

      case ({do_b_push, do_b_pop})
        2'b10:   b_count <= b_count + 1'b1;
        2'b01:   b_count <= b_count - 1'b1;
        default: b_count <= b_count;
      endcase
    end
  end
endmodule
