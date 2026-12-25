// SoC Peripheral & NoC Telemetry Hub (Node 0,1):
//   0x4060_0000 .. 0x4060_0FFF : UART Lite (TX=0x04, STAT=0x08), SIM_EXIT=0xFF0, SOC_CYCLE=0xFF8
//   0x5000_0000 .. 0x5000_0FFF : NoC Router & Memory Request Telemetry Counters
module soc_periph_hub
  import soc_arch_pkg::*;
#(
  parameter int unsigned AXI_ID_W = 20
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

  // Telemetry inputs
  input  logic [63:0]         stat_vn_req_flits [4],
  input  logic [63:0]         stat_vn_rsp_flits [4],
  input  logic [63:0]         stat_stall_cycles [4],
  input  logic [63:0]         stat_pkt_injected [4],
  input  logic [63:0]         stat_mem_read_reqs,
  input  logic [63:0]         stat_mem_write_reqs,

`ifdef SYNTHESIS
  output logic        uart_tx_valid,
  output logic [7:0]  uart_tx_data,
  input  logic        uart_tx_ready,
`endif
  // Simulation control outputs
  output logic [63:0]         soc_cycle_cnt,
  output logic                sim_exit_req,
  output logic [31:0]         sim_exit_code
);
`ifndef SYNTHESIS
  import "DPI-C" function void dpi_uart_putc(input byte ch);
`endif

  // Global SoC cycle counter
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) soc_cycle_cnt <= 64'd0;
    else        soc_cycle_cnt <= soc_cycle_cnt + 64'd1;
  end

  // Write channel (single-beat MMIO)
  typedef enum logic [1:0] { WR_IDLE, WR_DATA, WR_RESP } wr_state_t;
  wr_state_t            wr_state;
  logic [63:0]          wr_addr_r;
  logic [AXI_ID_W-1:0]  wr_id_r;

  assign s_axi_awready = (wr_state == WR_IDLE);
`ifdef SYNTHESIS
  // The sink can stall only writes to the TX byte. Backpressure propagates
  // to the AXI master, which keeps WDATA and WSTRB stable until acceptance.
  wire tx_byte = (wr_addr_r >= UART_BASE && wr_addr_r < UART_END) &&
                 (wr_addr_r[11:3] == 0) && s_axi_wstrb[4];
  assign uart_tx_data  = s_axi_wdata[39:32];
  assign uart_tx_valid = (wr_state == WR_DATA) && s_axi_wvalid && tx_byte;
  assign s_axi_wready  = (wr_state == WR_DATA) && (!tx_byte || uart_tx_ready);
`else
  assign s_axi_wready  = (wr_state == WR_DATA);
`endif
  assign s_axi_bvalid  = (wr_state == WR_RESP);
  assign s_axi_bid     = wr_id_r;
  assign s_axi_bresp   = 2'b00;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_state      <= WR_IDLE;
      wr_addr_r     <= 64'd0;
      wr_id_r       <= '0;
      sim_exit_req  <= 1'b0;
      sim_exit_code <= 32'd0;
    end else begin
      case (wr_state)
        WR_IDLE: begin
          if (s_axi_awvalid) begin
            wr_addr_r <= s_axi_awaddr;
            wr_id_r   <= s_axi_awid;
            wr_state  <= WR_DATA;
          end
        end
        WR_DATA: begin
          if (s_axi_wvalid && s_axi_wready) begin
            automatic logic [63:0] wval64 = s_axi_wdata[(wr_addr_r[4:3] * 64) +: 64];
            automatic logic [7:0]  wstrb8 = s_axi_wstrb[(wr_addr_r[4:3] * 8) +: 8];
            if (wr_addr_r >= UART_BASE && wr_addr_r < UART_END) begin
              automatic logic [11:0] off = wr_addr_r[11:0];
              if (off[11:3] == 9'd0 && wstrb8[4]) begin
                // UART TX at +0x004
`ifndef SYNTHESIS
                dpi_uart_putc(wval64[39:32]);
`endif
              end else if ((off & 12'hFF8) == SIM_EXIT_OFF) begin
                // SIM_EXIT at +0xFF0
                if (wval64[0]) begin
                  sim_exit_req  <= 1'b1;
                  sim_exit_code <= {1'b0, wval64[31:1]};
                end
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

  // Read channel (single-beat MMIO)
  typedef enum logic { RD_IDLE, RD_RESP } rd_state_t;
  rd_state_t           rd_state;
  logic [AXI_ID_W-1:0] rd_id_r;
  logic [63:0]         rd_val_r;

  assign s_axi_arready = (rd_state == RD_IDLE);
  assign s_axi_rvalid  = (rd_state == RD_RESP);
  assign s_axi_rid     = rd_id_r;
  assign s_axi_rlast   = 1'b1;
  assign s_axi_rresp   = 2'b00;
  assign s_axi_rdata   = {4{rd_val_r}};

  function automatic logic [63:0] read_mmio64(input logic [63:0] addr);
    logic [63:0] aligned_addr = {addr[63:3], 3'b000};
    logic [63:0] val = 64'd0;
    if (aligned_addr >= UART_BASE && aligned_addr < UART_END) begin
      logic [11:0] off = aligned_addr[11:0];
      if (off == 12'h008) begin
        // UART_STAT at +0x008 (low 32 bits): TX FIFO empty (bit 2)
        val = 64'h0000_0000_0000_0004;
      end else if (off == SOC_CYCLE_OFF) begin
        val = soc_cycle_cnt;
      end
    end else if (aligned_addr >= NOC_PERF_BASE && aligned_addr < NOC_PERF_END) begin
      logic [11:0] off = aligned_addr[11:0];
      if (off < 12'h080) begin
        logic [1:0] r = off[6:5];
        case (off[4:3])
          2'd0: val = stat_vn_req_flits[r];
          2'd1: val = stat_vn_rsp_flits[r];
          2'd2: val = stat_stall_cycles[r];
          2'd3: val = stat_pkt_injected[r];
        endcase
      end else if (off == 12'h100) begin
        val = stat_mem_read_reqs;
      end else if (off == 12'h108) begin
        val = stat_mem_write_reqs;
      end
    end
    return val;
  endfunction

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rd_state <= RD_IDLE;
      rd_id_r  <= '0;
      rd_val_r <= 64'd0;
    end else begin
      if (rd_state == RD_IDLE) begin
        if (s_axi_arvalid) begin
          rd_id_r  <= s_axi_arid;
          rd_val_r <= read_mmio64(s_axi_araddr);
          rd_state <= RD_RESP;
        end
      end else begin
        if (s_axi_rready) begin
          rd_state <= RD_IDLE;
        end
      end
    end
  end
endmodule
